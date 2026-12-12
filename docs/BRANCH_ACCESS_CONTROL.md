# Branch Access Control - Hajji Showroom ERP

## Overview

Strict multi-branch isolation ensuring users can only access data from branches they are explicitly assigned to, with role-based exceptions for administrative roles.

## Architecture

### Branch Assignment Model

Users are assigned to branches via the `user_branches` junction table:

```sql
user_branches (
  id uuid PRIMARY KEY,
  user_id uuid REFERENCES profiles(id),
  branch_id uuid REFERENCES branches(id),
  is_primary boolean DEFAULT false,
  assigned_by uuid REFERENCES profiles(id),
  assigned_at timestamptz DEFAULT now(),
  is_active boolean DEFAULT true
)
```

### Role-Based Branch Access

| Role | Branch Access |
|------|---------------|
| Super Administrator | All branches (no restriction) |
| Business Owner | All branches (no restriction) |
| General Manager | All branches (no restriction) |
| Branch Manager | Assigned branches only |
| All other roles | Assigned branches only |

## Implementation Layers

### 1. Database Level (RLS Policies)

All branch-scoped tables have RLS policies filtering by `branch_id`:

```sql
-- Example: Sales table
CREATE POLICY "Users can view sales in their branch" ON sales
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND (
        p.branch_id = sales.branch_id
        OR p.role_id IN (
          SELECT r.id FROM roles r
          WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
        )
      )
    )
  );
```

Tables with branch isolation:
- `sales`, `cash_registers`, `employees`
- `inventory_stocks`, `stock_movements`
- `payments`, `sale_items`
- `audit_logs`, `sync_queue`

### 2. Server-Side Authorization

**File:** `src/lib/auth-utils.ts`

```typescript
// Check branch access
async function canAccessBranch(userId: string, branchId: string): Promise<boolean>

// Get user's accessible branches
async function getUserBranches(userId: string): Promise<string[]>

// Permission check with branch context
async function hasPermissionServer(
  userId: string,
  permissionCode: string,
  branchId?: string
): Promise<boolean>
```

### 3. Middleware Protection

**File:** `middleware.ts`

Validates session on every request. For admin routes, additional role checks are performed in server components.

### 4. Client-Side Enforcement

Components receive filtered data. Branch context is passed to all data fetching functions.

## Branch Context in Queries

### Required Pattern

Every data query must include branch filter:

```typescript
// ❌ Wrong - no branch filter
const { data } = await supabase.from('sales').select('*');

// ✅ Correct - branch filtered
const branchId = await getUserBranchId(userId);
const { data } = await supabase
  .from('sales')
  .select('*')
  .eq('branch_id', branchId);
```

### Automatic Branch Filtering via RLS

With proper RLS policies, branch filtering is automatic:

```typescript
// RLS automatically filters by user's branch
const { data } = await supabase
  .from('sales')
  .select('*');
// Returns only sales from user's branch
```

## Branch Assignment API

### Assign User to Branch
```sql
INSERT INTO user_branches (user_id, branch_id, assigned_by)
VALUES ('user-uuid', 'branch-uuid', 'admin-uuid');
```

### Get User's Branches
```typescript
const branches = await getUserBranches(userId);
// Returns array of branch IDs user can access
```

### Check Access
```typescript
const hasAccess = await canAccessBranch(userId, branchId);
// Returns true/false
```

## Cross-Branch Operations

### Restricted Operations
- Users cannot view other branches' data
- Cannot create records in other branches
- Cannot update/delete records in other branches
- Admin exceptions are audited

### Admin Override
Super Administrator, Business Owner, General Manager can:
- Access all branches
- View cross-branch reports
- Assign users to branches they don't manage

All admin actions are logged in `audit_logs` and `auth_events`.

## Testing Branch Isolation

### Test Scenarios

1. **Branch Manager Access Own Branch**
   - Should see all data in assigned branch
   - Should NOT see data in other branches

2. **Cashier Access Own Branch**
   - Should process sales in assigned branch
   - Should NOT process sales in other branches

3. **General Manager Cross-Branch**
   - Should see all branches
   - Should create users in any branch

4. **Employee Cross-Branch Attempt**
   - Should be denied access to other branches
   - Should see access denied error

### RLS Test Queries

```sql
-- Test as different users
SET ROLE authenticated;
SET request.jwt.claims = '{"sub": "user-uuid"}';

-- Should only return user's branch data
SELECT * FROM sales;
SELECT * FROM cash_registers;
SELECT * FROM inventory_stocks;
```

## Security Best Practices

1. **Never trust browser branch_id** - Always verify server-side
2. **Use RLS as primary defense** - Database enforces isolation
3. **Log all cross-branch attempts** - Audit trail for security
4. **Regular access reviews** - Quarterly branch assignment audits
5. **Revoke access immediately** - On role change or termination

## Monitoring

- `auth_events` table logs branch access attempts
- `audit_logs` records administrative branch changes
- Dashboard shows active branch assignments

## Migration Notes

When adding new branch-scoped tables:
1. Add `branch_id` column with FK to `branches`
2. Enable RLS
3. Add SELECT/INSERT/UPDATE/DELETE policies
4. Add branch filter indexes
5. Update `getUserBranches` if needed