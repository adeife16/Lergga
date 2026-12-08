export const PERMISSION_MODULES = [
  'iam',
  'audit',
  'governance',
  'documents',
  'notifications',
  'investors',
  'compliance',
  'ledger',
  'investments',
  'treasury',
  'payments',
  'petty_cash',
  'hr',
  'people',
  'analytics',
] as const;

export type PermissionModule = (typeof PERMISSION_MODULES)[number];

export const PERMISSION_KEY_PATTERN = /^[a-z_]+\.[a-z_]+\.[a-z_]+$/;

export function isValidPermissionKey(key: string): boolean {
  return PERMISSION_KEY_PATTERN.test(key);
}
