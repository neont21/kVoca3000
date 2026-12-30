import * as logger from 'firebase-functions/logger';
import { defineSecret } from 'firebase-functions/params';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import {
  ALLOWED_APPLE_CLIENT_IDS,
  DEFAULT_APPLE_CLIENT_ID,
  revokeAppleAuthorizationCode,
} from './apple_revoke';

const appleTeamIdSecret = defineSecret('APPLE_TEAM_ID');
const appleKeyIdSecret = defineSecret('APPLE_KEY_ID');
const applePrivateKeySecret = defineSecret('APPLE_PRIVATE_KEY');

/**
 * 계정 탈퇴 시 Sign in with Apple 토큰을 Apple 서버(`/auth/revoke`)에서 폐기합니다.
 *
 * - 반드시 인증된 Firebase 사용자(`request.auth`)만 호출할 수 있습니다.
 * - Apple `.p8` 비밀키는 Firebase Secret Manager(`APPLE_PRIVATE_KEY`)에서만 읽습니다.
 */
export const revokeAppleToken = onCall(
  {
    region: 'asia-northeast3',
    invoker: 'public',
    secrets: [appleTeamIdSecret, appleKeyIdSecret, applePrivateKeySecret],
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError(
        'unauthenticated',
        '로그인된 사용자만 Apple 토큰 폐기를 요청할 수 있습니다.',
      );
    }

    const payload = request.data as Record<string, unknown> | undefined;
    const authorizationCode =
      typeof payload?.authorizationCode === 'string'
        ? payload.authorizationCode.trim()
        : '';
    if (!authorizationCode) {
      throw new HttpsError(
        'invalid-argument',
        '유효한 Apple authorizationCode가 필요합니다.',
      );
    }

    const requestedClientId =
      typeof payload?.clientId === 'string' && payload.clientId.trim() !== ''
        ? payload.clientId.trim()
        : DEFAULT_APPLE_CLIENT_ID;
    if (!ALLOWED_APPLE_CLIENT_IDS.has(requestedClientId)) {
      throw new HttpsError(
        'invalid-argument',
        '허용되지 않은 Apple clientId입니다.',
      );
    }

    try {
      await revokeAppleAuthorizationCode({
        authorizationCode,
        clientId: requestedClientId,
        teamId: appleTeamIdSecret.value(),
        keyId: appleKeyIdSecret.value(),
        privateKeyPem: applePrivateKeySecret.value(),
      });
      return { revoked: true };
    } catch (error) {
      const detail = error instanceof Error ? error.message : String(error);
      logger.error('revokeAppleToken failed', { detail });
      throw new HttpsError(
        'internal',
        `Apple 토큰 폐기에 실패했습니다: ${detail}`,
      );
    }
  },
);
