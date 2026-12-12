# RBAC Permission Model - Hajji Showroom ERP

## Overview

A flexible Role-Based Access Control (RBAC) system with granular permissions by module and action, supporting branch-level authorization and role hierarchy.

## Core Concepts

### Roles
Predefined roles with hierarchical privilege levels:

| Role | Hierarchy Level | Description |
|------|----------------|-------------|
| Super Administrator | 100 | Full system access, all branches |
| Business Owner | 90 | Full business access, all branches |
| General Manager | 80 | Operational access, all branches |
| Branch Manager | 70 | Branch-level management |
| HR Manager | 60 | Human resources management |
| Accountant | 50 | Financial and accounting |
| Inventory Manager | 40 | Inventory and stock |
| Sales Employee | 30 | Sales operations |
| Cashier | 20 | POS and transactions |
| Employee | 10 | Basic access |
| Custom Role | 0 | Defined by admin |

### Permissions
Granular permissions following the pattern: `module.action`

**Modules (26):**
- Dashboard, Users, Roles, Permissions, Branches, Warehouses
- Products, Inventory, Stock Movements, Customers, Loyalty
- NFC Cards, QR Credentials, POS, Sales, Payments, Cash Registers
- Finance, Accounting, Employees, Suppliers, Purchases
- Reports, Documents, Settings, Audit Logs

**Actions (8):**
- `view` - Read access
- `create` - Create new records
- `update` - Modify existing records
- `delete` - Remove records
- `approve` - Approve workflows
- `export` - Export data
- `manage` - Full management
- `assign` - Assign to users

**Total Permissions:** 103 system permissions

### Branch-Level Access
Users are assigned to branches via `user_branches` table. All data access is filtered by branch_id.

## Database Schema

### Key Tables

```sql
-- Roles
roles (id, name, description, created_at)

-- Permission Definitions
permission_definitions (id, code, module, action, description, is_system)

-- User-Role Assignments (with branch)
user_roles (id, user_id, role_id, branch_id, assigned_by, assigned_at, expires_at, is_active)

-- User-Branch Assignments
user_branches (id, user_id, branch_id, is_primary, assigned_by, assigned_at, is_active)

-- Role-Permission Assignments (with branch)
role_permissions (role_id, permission_id, branch_id)
```

## Permission Checking

### Server-Side Functions

**File:** `src/lib/auth-utils.ts`

```typescript
// Check specific permission
async function hasPermissionServer(
  userId: string,
  permissionCode: string,
  branchId?: string
): Promise<boolean>

// Require permission (throws if unauthorized)
async function requirePermission(
  userId: string,
  permissionCode: string,
  branchId?: string
): Promise<void>

// Check branch access
async function canAccessBranch(userId: string, branchId: string): Promise<boolean>

// Get user's accessible branches
async function getUserBranches(userId: string): Promise<string[]>

// Get full user with roles, branches, permissions
async function getCurrentUser(): Promise<AuthUser | null>
```

### Client-Side Utilities

**File:** `src/lib/permissions.ts`

```typescript
// Create permission code
createPermissionCode(module: string, action: string): string

// Check permission
hasPermission(permissions: Permission[], module: string, action: string): boolean

// Check any of multiple permissions
hasAnyPermission(permissions: Permission[], checks: Array<{module, action}>): boolean

// Check all permissions
hasAllPermissions(permissions: Permission[], checks: Array<{module, action}>): boolean

// Role hierarchy check
canManageRole(currentRole: string, targetRole: string): boolean
```

## Role Hierarchy Rules

- Users can only manage roles lower in hierarchy
- Super Administrator can manage all roles
- Business Owner can manage all except Super Administrator
- General Manager can manage Branch Manager and below
- Branch Manager can manage Cashier, Sales Employee, Employee

## Branch Isolation Rules

1. Users can only access branches assigned in `user_branches`
2. Super Administrator, Business Owner, General Manager bypass branch restrictions
3. All queries must include branch_id filter
4. RLS policies enforce branch-level isolation at database level

## RLS Policies

All 26 business tables + 4 new RBAC tables have RLS enabled with branch-aware policies:

- **SELECT:** Filter by user's branch or admin role
- **INSERT:** Admin roles only for management tables
- **UPDATE:** Admin roles only for management tables
- **DELETE:** Admin roles only for management tables

## API Usage Examples

### Check Permission in Server Component
```typescript
const user = await getCurrentUser();
if (!user) return redirect('/login');

if (!hasPermission(user.permissions, 'Finance', 'view')) {
  return <Unauthorized />;
}
```

### Check Permission in API Route
```typescript
const supabase = await createClient();
const { data: { user } } = await supabase.auth.getUser();

if (!user) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });

const authorized = await hasPermissionServer(user.id, 'finance.view', branchId);
if (!authorized) return NextResponse.json({ error: 'Forbidden' }, { status: 403 });
```

### Require Permission (Throws)
```typescript
await requirePermission(user.id, 'users.create', branchId);
// Throws if unauthorized
```

## Admin Interface

### Routes
- `/admin/users` - User management
- `/admin/roles` - Role management
- `/admin/permissions` - Permission matrix
- `/admin/branches` - Branch management
- `/admin/security` - Security overview
- `/admin/audit-logs` - Audit trail

### User Management Features
- List users with search/filter
- Create/invite users
- Activate/deactivate accounts
- Assign roles (respecting hierarchy)
- Assign branches
- View user activity

### Role Management Features
- Create/edit/delete roles
- Duplicate roles
- Configure permissions via matrix
- Set branch-specific permissions
- Prevent deletion of system roles

## Security Considerations

1. **Never trust browser-supplied roles/branch IDs** - Always verify server-side
2. **No user_metadata for authorization** - Use database records only
3. **Service-role key never exposed** - Only anon key in client
4. **No broad authenticated access** - Explicit permissions required
5. **Cross-branch access tested** - RLS policies prevent data leakage
6. **Privilege escalation prevented** - Role hierarchy enforced

## Testing

```bash
# Run all checks
npm run lint
npx tsc --noEmit
npm run build

# Supabase migration validation
supabase db reset
supabase db lint
```