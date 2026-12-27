import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import { describe, it } from 'node:test';
import {
  buildAppleClientSecretJwt,
  DEFAULT_APPLE_CLIENT_ID,
  revokeAppleAuthorizationCode,
} from './apple_revoke';

function decodeBase64UrlJson(segment: string): Record<string, unknown> {
  const normalized = segment.replaceAll('-', '+').replaceAll('_', '/');
  const padding = '='.repeat((4 - (normalized.length % 4)) % 4);
  return JSON.parse(
    Buffer.from(`${normalized}${padding}`, 'base64').toString('utf8'),
  ) as Record<string, unknown>;
}

describe('apple_revoke', () => {
  const { privateKey, publicKey } = crypto.generateKeyPairSync('ec', {
    namedCurve: 'P-256',
  });
  const privateKeyPem = privateKey
    .export({ type: 'pkcs8', format: 'pem' })
    .toString();

  it('ES256 client_secret JWT를 표준 클레임과 유효한 서명으로 생성한다', () => {
    const escapedPem = privateKeyPem.replaceAll('\n', '\\n');
    const token = buildAppleClientSecretJwt({
      teamId: 'TEAM123456',
      keyId: 'KEY9876543',
      clientId: DEFAULT_APPLE_CLIENT_ID,
      privateKeyPem: escapedPem,
      nowSeconds: 1_700_000_000,
    });

    const parts = token.split('.');
    assert.equal(parts.length, 3);

    const header = decodeBase64UrlJson(parts[0]);
    const payload = decodeBase64UrlJson(parts[1]);
    assert.equal(header.alg, 'ES256');
    assert.equal(header.kid, 'KEY9876543');
    assert.equal(payload.iss, 'TEAM123456');
    assert.equal(payload.sub, DEFAULT_APPLE_CLIENT_ID);
    assert.equal(payload.aud, 'https://appleid.apple.com');
    assert.equal(payload.iat, 1_700_000_000);
    assert.equal(payload.exp, 1_700_000_300);

    const signingInput = Buffer.from(`${parts[0]}.${parts[1]}`, 'utf8');
    const rawSignature = Buffer.from(
      parts[2].replaceAll('-', '+').replaceAll('_', '/'),
      'base64',
    );
    const verified = crypto.verify(
      'sha256',
      signingInput,
      { key: publicKey, dsaEncoding: 'ieee-p1363' },
      rawSignature,
    );
    assert.equal(verified, true);
  });

  it('authorization_code를 /auth/token으로 교환한 뒤 /auth/revoke로 폐기한다', async () => {
    const calls: Array<{ url: string; body: URLSearchParams }> = [];
    const mockFetch: typeof fetch = async (input, init) => {
      const url = typeof input === 'string' ? input : input.toString();
      const body = new URLSearchParams(String(init?.body ?? ''));
      calls.push({ url, body });

      if (url.endsWith('/auth/token')) {
        return new Response(
          JSON.stringify({ refresh_token: 'apple-refresh-token-xyz' }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        );
      }
      return new Response('', { status: 200 });
    };

    await revokeAppleAuthorizationCode({
      authorizationCode: 'auth-code-123',
      clientId: DEFAULT_APPLE_CLIENT_ID,
      teamId: 'TEAM123456',
      keyId: 'KEY9876543',
      privateKeyPem,
      fetchFn: mockFetch,
    });

    assert.equal(calls.length, 2);
    assert.equal(calls[0].url, 'https://appleid.apple.com/auth/token');
    assert.equal(calls[0].body.get('code'), 'auth-code-123');
    assert.equal(calls[0].body.get('grant_type'), 'authorization_code');
    assert.equal(calls[1].url, 'https://appleid.apple.com/auth/revoke');
    assert.equal(calls[1].body.get('token'), 'apple-refresh-token-xyz');
    assert.equal(calls[1].body.get('token_type_hint'), 'refresh_token');
  });

  it('Apple /auth/revoke가 실패 응답을 반환하면 예외를 발생시킨다', async () => {
    const mockFetch: typeof fetch = async (input) => {
      const url = typeof input === 'string' ? input : input.toString();
      if (url.endsWith('/auth/token')) {
        return new Response(
          JSON.stringify({ access_token: 'apple-access-token-abc' }),
          { status: 200, headers: { 'Content-Type': 'application/json' } },
        );
      }
      return new Response('invalid_client', { status: 400 });
    };

    await assert.rejects(
      () =>
        revokeAppleAuthorizationCode({
          authorizationCode: 'auth-code-123',
          clientId: DEFAULT_APPLE_CLIENT_ID,
          teamId: 'TEAM123456',
          keyId: 'KEY9876543',
          privateKeyPem,
          fetchFn: mockFetch,
        }),
      /Apple \/auth\/revoke 호출 실패 \(HTTP 400\)/,
    );
  });
});
