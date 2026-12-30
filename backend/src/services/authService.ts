import crypto from 'crypto';

const TOKEN_SECRET = process.env.JWT_SECRET ?? 'pickupsafe-dev-secret-change-in-production';

export interface AuthTokenPayload {
  sub: string;
  role: 'PARENT' | 'CLASS_TEACHER' | 'DRIVER' | 'ADMIN';
  email: string;
  fullName: string;
  exp: number;
}

export function hashPassword(password: string): string {
  const salt = crypto.randomBytes(16).toString('hex');
  const hash = crypto.scryptSync(password, salt, 64).toString('hex');
  return `${salt}:${hash}`;
}

export function verifyPassword(password: string, storedHash: string): boolean {
  if (!storedHash.includes(':')) {
    // Fallback for plain dev/seed hashes
    return password === storedHash;
  }
  const [salt, original] = storedHash.split(':');
  const derived = crypto.scryptSync(password, salt, 64);
  const originalBuf = Buffer.from(original, 'hex');
  if (derived.length !== originalBuf.length) return false;
  return crypto.timingSafeEqual(derived, originalBuf);
}

export function signToken(payload: Omit<AuthTokenPayload, 'exp'>, ttlSeconds = 60 * 60 * 8): string {
  const header = Buffer.from(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).toString('base64url');
  const body: AuthTokenPayload = { ...payload, exp: Math.floor(Date.now() / 1000) + ttlSeconds };
  const encodedBody = Buffer.from(JSON.stringify(body)).toString('base64url');
  const sig = crypto.createHmac('sha256', TOKEN_SECRET).update(`${header}.${encodedBody}`).digest('base64url');
  return `${header}.${encodedBody}.${sig}`;
}

export function verifyToken(token: string): AuthTokenPayload | null {
  try {
    const [header, encodedBody, sig] = token.split('.');
    if (!header || !encodedBody || !sig) return null;
    const expected = crypto.createHmac('sha256', TOKEN_SECRET).update(`${header}.${encodedBody}`).digest('base64url');
    if (sig !== expected) return null;
    const payload = JSON.parse(Buffer.from(encodedBody, 'base64url').toString('utf8')) as AuthTokenPayload;
    if (payload.exp < Math.floor(Date.now() / 1000)) return null;
    return payload;
  } catch {
    return null;
  }
}

export function generatePin(digits = 4): string {
  const max = 10 ** digits;
  return String(crypto.randomInt(0, max)).padStart(digits, '0');
}

export function getRoleDashboardPath(role: AuthTokenPayload['role']): string {
  const map: Record<AuthTokenPayload['role'], string> = {
    PARENT: '/dashboard.html?role=PARENT',
    CLASS_TEACHER: '/dashboard.html?role=CLASS_TEACHER',
    DRIVER: '/dashboard.html?role=DRIVER',
    ADMIN: '/dashboard.html?role=ADMIN',
  };
  return map[role] ?? '/dashboard.html';
}
