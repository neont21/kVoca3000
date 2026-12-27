import crypto from 'node:crypto';

/** Apple OAuth 토큰 교환 엔드포인트. */
const APPLE_TOKEN_ENDPOINT = 'https://appleid.apple.com/auth/token';

/** Apple Sign in with Apple 토큰 폐기 엔드포인트 (App Store 심사 가이드라인 5.1.1(v)). */
const APPLE_REVOKE_ENDPOINT = 'https://appleid.apple.com/auth/revoke';

/** 케이보카 3000 iOS·iPadOS 번들 ID (허용된 Apple Client ID 기본값). */
export const DEFAULT_APPLE_CLIENT_ID = 'com.neonsigntrap.kVoca3000';

/** 허용된 Apple Client ID 목록. */
export const ALLOWED_APPLE_CLIENT_IDS: ReadonlySet<string> = new Set<string>([
  DEFAULT_APPLE_CLIENT_ID,
]);

/** ES256 Apple `client_secret` JWT 생성에 필요한 파라미터입니다. */
export interface AppleClientSecretParams {
  readonly teamId: string;
  readonly keyId: string;
  readonly clientId: string;
  readonly privateKeyPem: string;
  readonly nowSeconds?: number;
}

/** Apple `authorization_code` 기반 토큰 교환 및 폐기에 필요한 파라미터입니다. */
export interface RevokeAppleCodeParams {
  readonly authorizationCode: string;
  readonly clientId: string;
  readonly teamId: string;
  readonly keyId: string;
  readonly privateKeyPem: string;
  readonly fetchFn?: typeof fetch;
}

/** Apple `/auth/token` 응답 페이로드의 필요한 필드만 정의합니다. */
interface AppleTokenResponse {
  readonly refresh_token?: string;
  readonly access_token?: string;
  readonly error?: string;
}

function encodeBase64Url(input: Buffer | string): string {
  const buffer = typeof input === 'string' ? Buffer.from(input, 'utf8') : input;
  return buffer
    .toString('base64')
    .replaceAll('+', '-')
    .replaceAll('/', '_')
    .replaceAll('=', '');
}

/**
 * Secret Manager 등에 이스케이프된 `\n` 형태로 저장된 PEM 비밀키 문자열을
 * 표준 개행 문자로 정규화합니다.
 */
export function normalizePrivateKeyPem(rawPem: string): string {
  return rawPem.trim().replaceAll('\\n', '\n');
}

/**
 * Node.js 내장 `node:crypto`로 Apple Sign in with Apple ES256 `client_secret` JWT를 생성합니다.
 *
 * JWS ES256 표준(RFC 7515)에 따라 `dsaEncoding: 'ieee-p1363'`(64바이트 raw R||S)을 사용합니다.
 */
export function buildAppleClientSecretJwt(
  params: AppleClientSecretParams,
): string {
  const issuedAt = params.nowSeconds ?? Math.floor(Date.now() / 1000);
  const expiresAt = issuedAt + 300; // 5분 단기 유효 토큰

  const header = encodeBase64Url(
    JSON.stringify({
      alg: 'ES256',
      kid: params.keyId.trim(),
      typ: 'JWT',
    }),
  );
  const payload = encodeBase64Url(
    JSON.stringify({
      iss: params.teamId.trim(),
      iat: issuedAt,
      exp: expiresAt,
      aud: 'https://appleid.apple.com',
      sub: params.clientId.trim(),
    }),
  );

  const signingInput = `${header}.${payload}`;
  const signature = crypto.sign('sha256', Buffer.from(signingInput, 'utf8'), {
    key: normalizePrivateKeyPem(params.privateKeyPem),
    dsaEncoding: 'ieee-p1363',
  });

  return `${signingInput}.${encodeBase64Url(signature)}`;
}

/**
 * 1회용 Apple `authorization_code`를 `/auth/token`으로 교환한 뒤
 * 발급된 토큰을 `/auth/revoke`로 즉시 폐기합니다.
 */
export async function revokeAppleAuthorizationCode(
  params: RevokeAppleCodeParams,
): Promise<void> {
  const trimmedCode = params.authorizationCode.trim();
  if (!trimmedCode) {
    throw new Error('Apple authorizationCode가 비어 있습니다.');
  }
  const trimmedClientId = params.clientId.trim();
  if (!ALLOWED_APPLE_CLIENT_IDS.has(trimmedClientId)) {
    throw new Error(`허용되지 않은 Apple clientId입니다: ${trimmedClientId}`);
  }

  const clientSecret = buildAppleClientSecretJwt({
    teamId: params.teamId,
    keyId: params.keyId,
    clientId: trimmedClientId,
    privateKeyPem: params.privateKeyPem,
  });
  const fetchImpl = params.fetchFn ?? fetch;

  // 1단계: authorization_code → refresh_token / access_token 교환
  const tokenBody = new URLSearchParams({
    client_id: trimmedClientId,
    client_secret: clientSecret,
    code: trimmedCode,
    grant_type: 'authorization_code',
  });
  const tokenResponse = await fetchImpl(APPLE_TOKEN_ENDPOINT, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: tokenBody.toString(),
  });

  if (!tokenResponse.ok) {
    const errorBody = await tokenResponse.text();
    throw new Error(
      `Apple /auth/token 교환 실패 (HTTP ${tokenResponse.status}): ${errorBody}`,
    );
  }

  const tokenJson = (await tokenResponse.json()) as AppleTokenResponse;
  const tokenToRevoke = tokenJson.refresh_token ?? tokenJson.access_token;
  if (!tokenToRevoke) {
    throw new Error(
      `Apple /auth/token 응답에 폐기할 토큰이 없습니다: ${tokenJson.error ?? 'unknown'}`,
    );
  }
  const tokenTypeHint = tokenJson.refresh_token
    ? 'refresh_token'
    : 'access_token';

  // 2단계: Apple /auth/revoke 호출로 Apple ID 연결 해제
  const revokeBody = new URLSearchParams({
    client_id: trimmedClientId,
    client_secret: clientSecret,
    token: tokenToRevoke,
    token_type_hint: tokenTypeHint,
  });
  const revokeResponse = await fetchImpl(APPLE_REVOKE_ENDPOINT, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: revokeBody.toString(),
  });

  if (!revokeResponse.ok) {
    const errorBody = await revokeResponse.text();
    throw new Error(
      `Apple /auth/revoke 호출 실패 (HTTP ${revokeResponse.status}): ${errorBody}`,
    );
  }
}
