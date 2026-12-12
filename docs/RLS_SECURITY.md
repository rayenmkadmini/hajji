# RLS Security - Hajji Showroom ERP

## Overview

Row Level Security (RLS) is the primary data protection mechanism in PostgreSQL/Supabase. All 30 business tables have RLS enabled with explicit policies preventing unauthorized access.

## Current State

### Tables with RLS Enabled (30)

| Table | Policies | Branch Scoped | Notes |
|-------|----------|---------------|-------|
| roles | 2 | No | System roles |
| permissions | 2 | No | System permissions |
| role_permissions | 4 | Yes | Branch-specific |
| profiles | 2 | Yes | Self + admin |
| branches | 1 | No | Admin + own |
| warehouses | 1 | Yes | Branch filtered |
| categories | 1 | No | All authenticated |
| brands | 1 | No | All authenticated |
| products | 2 | No | All authenticated |
| product_variants | 1 | No | All authenticated |
| inventory_stocks | 1 | Yes | Branch filtered |
| stock_movements | 1 | Yes | Branch filtered |
| customers | 1 | No | All authenticated |
| loyalty_accounts | 1 | No | All authenticated |
| nfc_cards | 1 | No | All authenticated |
| qr_credentials | 1 | No | All authenticated |
| loyalty_transactions | 1 | No | All authenticated |
| cash_registers | 1 | Yes | Branch filtered |
| sales | 1 | Yes | Branch filtered |
| sale_items | 1 | Yes | Via sales |
| payments | 1 | Yes | Via sales |
| financial_accounts | 1 | No | Finance roles |
| journal_entries | 1 | No | Finance roles |
| journal_lines | 1 | No | Finance roles |
| employees | 1 | Yes | Branch + HR |
| audit_logs | 1 | No | Admin only |
| sync_queue | 1 | No | Admin only |
| user_roles | 4 | Yes | Admin only |
| user_branches | 4 | Yes | Admin only |
| auth_events | 2 | No | Admin + system |
| permission_definitions | 2 | No | Super admin |

### Total Policies: ~50

## Policy Patterns

### 1. Self-Access (Profiles)
```sql
CREATE POLICY "Users can view their own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);
```

### 2. Branch-Filtered Access (Sales, Inventory, etc.)
```sql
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

### 3. Role-Based Access (Finance, HR, Audit)
```sql
CREATE POLICY "Finance managers can view journal entries" ON journal_entries
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager', 'Finance Manager', 'Accountant')
      )
    )
  );
```

### 4. Admin-Only Write Access (User Management)
```sql
CREATE POLICY "Admins can insert user roles" ON user_roles
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager', 'HR Manager')
      )
    )
  );
```

## Critical Security Rules

### ✅ DO
- Enable RLS on ALL business tables
- Use `USING` for SELECT, `WITH CHECK` for INSERT/UPDATE
- Filter by branch_id for branch-scoped data
- Check roles via profiles table (not user_metadata)
- Create separate policies for each operation (SELECT, INSERT, UPDATE, DELETE)
- Test policies with different user roles
- Log policy changes in audit_logs

### ❌ DON'T
- Grant access to `authenticated` role broadly
- Use `user_metadata` for authorization decisions
- Create policies without `WITH CHECK` for writes
- Allow public access to sensitive tables
- Use SECURITY DEFINER functions without careful review
- Skip RLS on "internal" tables

## Privilege Management

### Revoke Excess Privileges
```sql
-- Run after schema changes
DO $$
DECLARE
  tbl text;
BEGIN
  FOR tbl IN
    SELECT table_name
    FROM information_schema.tables
    WHERE table_schema = 'public'
      AND table_type = 'BASE TABLE'
      AND table_name NOT LIKE 'pg_%'
      AND table_name NOT LIKE 'auth_%'
  LOOP
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM anon, authenticated', tbl);
    EXECUTE format('GRANT SELECT ON TABLE public.%I TO anon, authenticated', tbl);
  END LOOP;
END $$;
```

### Verify RLS Status
```sql
SELECT
  c.relname as table_name,
  c.relrowsecurity as rls_enabled,
  count(p.policyname) as policy_count
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
LEFT JOIN pg_policies p ON p.tablename = c.relname AND p.schemaname = 'public'
WHERE n.nspname = 'public'
  AND c.relkind = 'r'
  AND c.relname NOT LIKE 'pg_%'
GROUP BY c.relname, c.relrowsecurity
ORDER BY c.relname;
```

## Ledger Immutability

### Financial Tables (Protected)
- `journal_entries` - No UPDATE/DELETE policies
- `journal_lines` - No UPDATE/DELETE policies
- `stock_movements` - Append-only via policies
- `loyalty_transactions` - Append-only via policies
- `audit_logs` - No UPDATE/DELETE policies

### Implementation
```sql
-- Only SELECT and INSERT policies exist
-- No UPDATE/DELETE policies = implicit deny
```

## Testing RLS

### Test as Different Users
```sql
-- Set role to test
SET ROLE authenticated;
SET request.jwt.claims = '{"sub": "user-uuid", "role": "authenticated"}';

-- Test queries
SELECT * FROM sales;           -- Should filter by branch
SELECT * FROM journal_entries; -- Should deny if not finance role
SELECT * FROM profiles;        -- Should only show own profile
```

### Automated Tests
```bash
# Run Supabase database tests
supabase test db

# Run integration tests
npm test
```

## Security Auditing

### Check for Policy Gaps
```sql
-- Tables without RLS
SELECT c.relname
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND c.relkind = 'r'
  AND c.relrowsecurity = false
  AND c.relname NOT LIKE 'pg_%';

-- Tables with RLS but no policies
SELECT c.relname
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
LEFT JOIN pg_policies p ON p.tablename = c.relname
WHERE n.nspname = 'public'
  AND c.relkind = 'r'
  AND c.relrowsecurity = true
  AND p.policyname IS NULL;
```

### Monitor Access Denials
```sql
-- Check auth_events for failed access
SELECT * FROM auth_events
WHERE event_type = 'access_denied'
ORDER BY created_at DESC;
```

## Migration Checklist

When adding new tables:
1. ☐ Add `branch_id` if branch-scoped
2. ☐ `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;`
3. ☐ Create SELECT policy with branch/role filter
4. ☐ Create INSERT policy (admin only or specific roles)
4. ☐ Create UPDATE policy with `WITH CHECK`
5. ☐ Create DELETE policy (admin only)
6. ☐ Add indexes on `branch_id`, `user_id`, foreign keys
7. ☐ Run `supabase db reset` to test
8. ☐ Verify with test queries as different roles

## Emergency Procedures

### Disable RLS Temporarily (Emergency Only)
```sql
-- DANGER: Only for emergency debugging
ALTER TABLE table_name DISABLE ROW LEVEL SECURITY;
-- MUST re-enable immediately after
```

### Revoke All Access
```sql
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon, authenticated;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO anon, authenticated;
```

## References
- [Supabase RLS Documentation](https://supabase.com/docs/guides/auth/row-level-security)
- [PostgreSQL RLS Documentation](https://www.postgresql.org/docs/current/ddl-rowsecurity.html)
- [Project Audit Report](PHASE_1_AUDIT_REPORT.md)
- [Branch Access Control](BRANCH_ACCESS_CONTROL.md)