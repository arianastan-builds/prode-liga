export const roles = ["ADMIN", "USER"] as const;

export type AppRole = (typeof roles)[number];

export function getAppRole(appMetadata: Record<string, unknown>): AppRole {
  return appMetadata.role === "ADMIN" ? "ADMIN" : "USER";
}
