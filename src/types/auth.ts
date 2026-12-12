// Authentication and Authorization Types

export type RoleName =
  | "Super Administrator"
  | "Business Owner"
  | "General Manager"
  | "Branch Manager"
  | "Accountant"
  | "Cashier"
  | "Inventory Manager"
  | "Sales Employee"
  | "HR Manager"
  | "Employee"
  | "Custom Role";

export type PermissionAction =
  | "view"
  | "create"
  | "update"
  | "delete"
  | "approve"
  | "export"
  | "manage"
  | "assign";

export type PermissionModule =
  | "Dashboard"
  | "Users"
  | "Roles"
  | "Permissions"
  | "Branches"
  | "Warehouses"
  | "Products"
  | "Inventory"
  | "Stock Movements"
  | "Customers"
  | "Loyalty"
  | "NFC Cards"
  | "QR Credentials"
  | "POS"
  | "Sales"
  | "Payments"
  | "Cash Registers"
  | "Finance"
  | "Accounting"
  | "Employees"
  | "Suppliers"
  | "Purchases"
  | "Reports"
  | "Documents"
  | "Settings"
  | "Audit Logs";

export type PermissionCode = `${Lowercase<PermissionModule>}.${PermissionAction}` | string;

export interface Permission {
  id: string;
  code: string;
  module: PermissionModule;
  action: PermissionAction;
  description: string;
  is_system: boolean;
}

export interface Role {
  id: string;
  name: RoleName | string;
  description: string | null;
  created_at: string;
  updated_at?: string;
}

export interface UserRole {
  id: string;
  user_id: string;
  role_id: string;
  branch_id: string | null;
  assigned_by: string | null;
  assigned_at: string;
  expires_at: string | null;
  is_active: boolean;
}

export interface UserBranch {
  id: string;
  user_id: string;
  branch_id: string;
  is_primary: boolean;
  assigned_by: string | null;
  assigned_at: string;
  is_active: boolean;
}

export interface Profile {
  id: string;
  full_name: string | null;
  email: string | null;
  phone: string | null;
  role_id: string | null;
  branch_id: string | null;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface AuthUser {
  id: string;
  email: string;
  profile: Profile | null;
  roles: Role[];
  branches: UserBranch[];
  permissions: Permission[];
}

export interface AuthEvent {
  id: string;
  user_id: string | null;
  event_type: string;
  ip_address: string | null;
  user_agent: string | null;
  metadata: Record<string, unknown>;
  created_at: string;
}

export type AuthEventType =
  | "login_success"
  | "login_failed"
  | "logout"
  | "password_reset"
  | "session_expired"
  | "account_locked"
  | "role_assigned"
  | "role_removed"
  | "permission_granted"
  | "permission_revoked"
  | "branch_assigned"
  | "branch_removed";
