import type { Permission, PermissionModule, PermissionAction } from "@/types/auth";

// Permission code format: module.action (e.g., "products.view", "finance.create")
export function createPermissionCode(module: PermissionModule, action: PermissionAction): string {
  return `${module.toLowerCase().replace(/\s+/g, "_")}.${action}`;
}

// Permission check utilities
export function hasPermission(
  permissions: Permission[],
  module: PermissionModule,
  action: PermissionAction
): boolean {
  const code = createPermissionCode(module, action);
  return permissions.some((p) => p.code === code);
}

export function hasAnyPermission(
  permissions: Permission[],
  checks: Array<{ module: PermissionModule; action: PermissionAction }>
): boolean {
  return checks.some(({ module, action }) => hasPermission(permissions, module, action));
}

export function hasAllPermissions(
  permissions: Permission[],
  checks: Array<{ module: PermissionModule; action: PermissionAction }>
): boolean {
  return checks.every(({ module, action }) => hasPermission(permissions, module, action));
}

// Permission groups for common access patterns
export const PERMISSION_GROUPS = {
  DASHBOARD: {
    VIEW: { module: "Dashboard" as PermissionModule, action: "view" as PermissionAction },
    EXPORT: { module: "Dashboard" as PermissionModule, action: "export" as PermissionAction },
  },
  USERS: {
    VIEW: { module: "Users" as PermissionModule, action: "view" as PermissionAction },
    CREATE: { module: "Users" as PermissionModule, action: "create" as PermissionAction },
    UPDATE: { module: "Users" as PermissionModule, action: "update" as PermissionAction },
    DELETE: { module: "Users" as PermissionModule, action: "delete" as PermissionAction },
    MANAGE: { module: "Users" as PermissionModule, action: "manage" as PermissionAction },
  },
  POS: {
    VIEW: { module: "POS" as PermissionModule, action: "view" as PermissionAction },
    CREATE: { module: "POS" as PermissionModule, action: "create" as PermissionAction },
    UPDATE: { module: "POS" as PermissionModule, action: "update" as PermissionAction },
    DELETE: { module: "POS" as PermissionModule, action: "delete" as PermissionAction },
    REFUND: { module: "POS" as PermissionModule, action: "approve" as PermissionAction },
  },
  FINANCE: {
    VIEW: { module: "Finance" as PermissionModule, action: "view" as PermissionAction },
    CREATE: { module: "Finance" as PermissionModule, action: "create" as PermissionAction },
    UPDATE: { module: "Finance" as PermissionModule, action: "update" as PermissionAction },
    DELETE: { module: "Finance" as PermissionModule, action: "delete" as PermissionAction },
    APPROVE: { module: "Finance" as PermissionModule, action: "approve" as PermissionAction },
    EXPORT: { module: "Finance" as PermissionModule, action: "export" as PermissionAction },
  },
  INVENTORY: {
    VIEW: { module: "Inventory" as PermissionModule, action: "view" as PermissionAction },
    CREATE: { module: "Inventory" as PermissionModule, action: "create" as PermissionAction },
    UPDATE: { module: "Inventory" as PermissionModule, action: "update" as PermissionAction },
    DELETE: { module: "Inventory" as PermissionModule, action: "delete" as PermissionAction },
    TRANSFER: { module: "Inventory" as PermissionModule, action: "manage" as PermissionAction },
  },
  PRODUCTS: {
    VIEW: { module: "Products" as PermissionModule, action: "view" as PermissionAction },
    CREATE: { module: "Products" as PermissionModule, action: "create" as PermissionAction },
    UPDATE: { module: "Products" as PermissionModule, action: "update" as PermissionAction },
    DELETE: { module: "Products" as PermissionModule, action: "delete" as PermissionAction },
    EXPORT: { module: "Products" as PermissionModule, action: "export" as PermissionAction },
  },
  CUSTOMERS: {
    VIEW: { module: "Customers" as PermissionModule, action: "view" as PermissionAction },
    CREATE: { module: "Customers" as PermissionModule, action: "create" as PermissionAction },
    UPDATE: { module: "Customers" as PermissionModule, action: "update" as PermissionAction },
    DELETE: { module: "Customers" as PermissionModule, action: "delete" as PermissionAction },
    EXPORT: { module: "Customers" as PermissionModule, action: "export" as PermissionAction },
  },
  EMPLOYEES: {
    VIEW: { module: "Employees" as PermissionModule, action: "view" as PermissionAction },
    CREATE: { module: "Employees" as PermissionModule, action: "create" as PermissionAction },
    UPDATE: { module: "Employees" as PermissionModule, action: "update" as PermissionAction },
    DELETE: { module: "Employees" as PermissionModule, action: "delete" as PermissionAction },
    VIEW_SALARY: { module: "Employees" as PermissionModule, action: "view" as PermissionAction },
  },
  REPORTS: {
    VIEW: { module: "Reports" as PermissionModule, action: "view" as PermissionAction },
    EXPORT: { module: "Reports" as PermissionModule, action: "export" as PermissionAction },
  },
  AUDIT_LOGS: {
    VIEW: { module: "Audit Logs" as PermissionModule, action: "view" as PermissionAction },
    EXPORT: { module: "Audit Logs" as PermissionModule, action: "export" as PermissionAction },
  },
} as const;

// Role hierarchy (higher number = more privileges)
export const ROLE_HIERARCHY: Record<string, number> = {
  "Super Administrator": 100,
  "Business Owner": 90,
  "General Manager": 80,
  "Branch Manager": 70,
  "HR Manager": 60,
  "Accountant": 50,
  "Inventory Manager": 40,
  "Sales Employee": 30,
  "Cashier": 20,
  "Employee": 10,
  "Custom Role": 0,
};

export function canManageRole(currentRole: string, targetRole: string): boolean {
  return (ROLE_HIERARCHY[currentRole] ?? 0) > (ROLE_HIERARCHY[targetRole] ?? 0);
}

export function isSuperAdmin(roleName: string): boolean {
  return roleName === "Super Administrator";
}
