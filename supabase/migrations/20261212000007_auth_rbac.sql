-- PHASE 2: AUTHENTICATION, RBAC & ADVANCED PERMISSIONS

-- =====================================================
-- STEP 1: User Roles Junction Table (Many-to-Many)
-- =====================================================
CREATE TABLE user_roles (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  role_id uuid NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
  branch_id uuid REFERENCES branches(id) ON DELETE CASCADE,
  assigned_by uuid REFERENCES profiles(id),
  assigned_at timestamptz DEFAULT now(),
  expires_at timestamptz,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(user_id, role_id, branch_id)
);

-- Indexes for performance
CREATE INDEX idx_user_roles_user_id ON user_roles(user_id);
CREATE INDEX idx_user_roles_role_id ON user_roles(role_id);
CREATE INDEX idx_user_roles_branch_id ON user_roles(branch_id);
CREATE INDEX idx_user_roles_active ON user_roles(is_active);

-- =====================================================
-- STEP 2: User Branches Junction Table (Many-to-Many)
-- =====================================================
CREATE TABLE user_branches (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  branch_id uuid NOT NULL REFERENCES branches(id) ON DELETE CASCADE,
  is_primary boolean DEFAULT false,
  assigned_by uuid REFERENCES profiles(id),
  assigned_at timestamptz DEFAULT now(),
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(user_id, branch_id)
);

-- Indexes for performance
CREATE INDEX idx_user_branches_user_id ON user_branches(user_id);
CREATE INDEX idx_user_branches_branch_id ON user_branches(branch_id);
CREATE INDEX idx_user_branches_active ON user_branches(is_active);

-- =====================================================
-- STEP 3: Authentication Events Table
-- =====================================================
CREATE TABLE auth_events (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES profiles(id) ON DELETE SET NULL,
  event_type text NOT NULL, -- login_success, login_failed, logout, password_reset, session_expired, etc.
  ip_address text,
  user_agent text,
  metadata jsonb DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now()
);

-- Indexes for audit queries
CREATE INDEX idx_auth_events_user_id ON auth_events(user_id);
CREATE INDEX idx_auth_events_event_type ON auth_events(event_type);
CREATE INDEX idx_auth_events_created_at ON auth_events(created_at);

-- =====================================================
-- STEP 4: Permission Definitions Table
-- =====================================================
CREATE TABLE permission_definitions (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  code text NOT NULL UNIQUE,
  module text NOT NULL,
  action text NOT NULL,
  description text,
  is_system boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Indexes
CREATE INDEX idx_permission_definitions_module ON permission_definitions(module);
CREATE INDEX idx_permission_definitions_action ON permission_definitions(action);
CREATE INDEX idx_permission_definitions_code ON permission_definitions(code);

-- =====================================================
-- STEP 5: Role Permissions Junction (Enhanced)
-- =====================================================
-- Add branch_id to existing role_permissions for branch-specific permissions
ALTER TABLE role_permissions ADD COLUMN branch_id uuid REFERENCES branches(id) ON DELETE CASCADE;
ALTER TABLE role_permissions ADD COLUMN permission_id_new uuid REFERENCES permission_definitions(id) ON DELETE CASCADE;

-- Create index
CREATE INDEX idx_role_permissions_branch_id ON role_permissions(branch_id);
CREATE INDEX idx_role_permissions_permission_id_new ON role_permissions(permission_id_new);

-- =====================================================
-- STEP 6: RLS for New Tables
-- =====================================================

-- User Roles RLS
ALTER TABLE user_roles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own roles" ON user_roles
  FOR SELECT USING (
    user_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager', 'HR Manager')
      )
    )
  );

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

CREATE POLICY "Admins can update user roles" ON user_roles
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager', 'HR Manager')
      )
    )
  );

CREATE POLICY "Admins can delete user roles" ON user_roles
  FOR DELETE USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager', 'HR Manager')
      )
    )
  );

-- User Branches RLS
ALTER TABLE user_branches ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own branches" ON user_branches
  FOR SELECT USING (
    user_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
      )
    )
  );

CREATE POLICY "Admins can insert user branches" ON user_branches
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
      )
    )
  );

CREATE POLICY "Admins can update user branches" ON user_branches
  FOR UPDATE USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
      )
    )
  );

CREATE POLICY "Admins can delete user branches" ON user_branches
  FOR DELETE USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
      )
    )
  );

-- Auth Events RLS (append-only for admins)
ALTER TABLE auth_events ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Admins can view auth events" ON auth_events
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
      )
    )
  );

CREATE POLICY "System can insert auth events" ON auth_events
  FOR INSERT WITH CHECK (true);

-- Permission Definitions RLS
ALTER TABLE permission_definitions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Authenticated users can view permission definitions" ON permission_definitions
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "Super admins can manage permission definitions" ON permission_definitions
  FOR ALL USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name = 'Super Administrator'
      )
    )
  );

-- =====================================================
-- STEP 7: Seed Default Roles
-- =====================================================
INSERT INTO roles (name, description) VALUES
  ('Super Administrator', 'Full system access with all permissions'),
  ('Business Owner', 'Full business access across all branches'),
  ('General Manager', 'Full operational access across all branches'),
  ('Branch Manager', 'Branch-level management access'),
  ('Accountant', 'Financial and accounting access'),
  ('Cashier', 'POS and sales operations'),
  ('Inventory Manager', 'Inventory and stock management'),
  ('Sales Employee', 'Sales operations'),
  ('HR Manager', 'Human resources management'),
  ('Employee', 'Basic employee access')
ON CONFLICT DO NOTHING;

-- =====================================================
-- STEP 8: Seed Default Permissions
-- =====================================================
INSERT INTO permission_definitions (code, module, action, description, is_system) VALUES
  -- Dashboard
  ('dashboard.view', 'Dashboard', 'view', 'View dashboard', true),
  ('dashboard.export', 'Dashboard', 'export', 'Export dashboard data', true),
  -- Users
  ('users.view', 'Users', 'view', 'View users', true),
  ('users.create', 'Users', 'create', 'Create users', true),
  ('users.update', 'Users', 'update', 'Update users', true),
  ('users.delete', 'Users', 'delete', 'Delete users', true),
  ('users.manage', 'Users', 'manage', 'Manage user roles and permissions', true),
  -- Roles
  ('roles.view', 'Roles', 'view', 'View roles', true),
  ('roles.create', 'Roles', 'create', 'Create roles', true),
  ('roles.update', 'Roles', 'update', 'Update roles', true),
  ('roles.delete', 'Roles', 'delete', 'Delete roles', true),
  ('roles.manage', 'Roles', 'manage', 'Manage role permissions', true),
  -- Permissions
  ('permissions.view', 'Permissions', 'view', 'View permissions', true),
  ('permissions.manage', 'Permissions', 'manage', 'Manage permissions', true),
  -- Branches
  ('branches.view', 'Branches', 'view', 'View branches', true),
  ('branches.create', 'Branches', 'create', 'Create branches', true),
  ('branches.update', 'Branches', 'update', 'Update branches', true),
  ('branches.delete', 'Branches', 'delete', 'Delete branches', true),
  -- Warehouses
  ('warehouses.view', 'Warehouses', 'view', 'View warehouses', true),
  ('warehouses.create', 'Warehouses', 'create', 'Create warehouses', true),
  ('warehouses.update', 'Warehouses', 'update', 'Update warehouses', true),
  ('warehouses.delete', 'Warehouses', 'delete', 'Delete warehouses', true),
  -- Products
  ('products.view', 'Products', 'view', 'View products', true),
  ('products.create', 'Products', 'create', 'Create products', true),
  ('products.update', 'Products', 'update', 'Update products', true),
  ('products.delete', 'Products', 'delete', 'Delete products', true),
  ('products.export', 'Products', 'export', 'Export products', true),
  -- Inventory
  ('inventory.view', 'Inventory', 'view', 'View inventory', true),
  ('inventory.create', 'Inventory', 'create', 'Create inventory adjustments', true),
  ('inventory.update', 'Inventory', 'update', 'Update inventory', true),
  ('inventory.delete', 'Inventory', 'delete', 'Delete inventory items', true),
  ('inventory.transfer', 'Inventory', 'manage', 'Transfer inventory between warehouses', true),
  -- Stock Movements
  ('stock_movements.view', 'Stock Movements', 'view', 'View stock movements', true),
  ('stock_movements.create', 'Stock Movements', 'create', 'Create stock movements', true),
  ('stock_movements.export', 'Stock Movements', 'export', 'Export stock movement history', true),
  -- Customers
  ('customers.view', 'Customers', 'view', 'View customers', true),
  ('customers.create', 'Customers', 'create', 'Create customers', true),
  ('customers.update', 'Customers', 'update', 'Update customers', true),
  ('customers.delete', 'Customers', 'delete', 'Delete customers', true),
  ('customers.export', 'Customers', 'export', 'Export customer data', true),
  -- Loyalty
  ('loyalty.view', 'Loyalty', 'view', 'View loyalty accounts', true),
  ('loyalty.create', 'Loyalty', 'create', 'Create loyalty accounts', true),
  ('loyalty.update', 'Loyalty', 'update', 'Update loyalty points', true),
  ('loyalty.approve', 'Loyalty', 'approve', 'Approve loyalty adjustments', true),
  -- NFC Cards
  ('nfc_cards.view', 'NFC Cards', 'view', 'View NFC cards', true),
  ('nfc_cards.create', 'NFC Cards', 'create', 'Create NFC cards', true),
  ('nfc_cards.update', 'NFC Cards', 'update', 'Update NFC cards', true),
  ('nfc_cards.delete', 'NFC Cards', 'delete', 'Delete NFC cards', true),
  -- QR Credentials
  ('qr_credentials.view', 'QR Credentials', 'view', 'View QR credentials', true),
  ('qr_credentials.create', 'QR Credentials', 'create', 'Create QR credentials', true),
  ('qr_credentials.update', 'QR Credentials', 'update', 'Update QR credentials', true),
  ('qr_credentials.delete', 'QR Credentials', 'delete', 'Delete QR credentials', true),
  -- POS
  ('pos.view', 'POS', 'view', 'View POS', true),
  ('pos.create', 'POS', 'create', 'Process sales', true),
  ('pos.update', 'POS', 'update', 'Update sales', true),
  ('pos.delete', 'POS', 'delete', 'Delete/cancel sales', true),
  ('pos.refund', 'POS', 'approve', 'Process refunds', true),
  -- Sales
  ('sales.view', 'Sales', 'view', 'View sales', true),
  ('sales.export', 'Sales', 'export', 'Export sales data', true),
  -- Payments
  ('payments.view', 'Payments', 'view', 'View payments', true),
  ('payments.create', 'Payments', 'create', 'Process payments', true),
  ('payments.update', 'Payments', 'update', 'Update payments', true),
  ('payments.delete', 'Payments', 'delete', 'Delete payments', true),
  -- Cash Registers
  ('cash_registers.view', 'Cash Registers', 'view', 'View cash registers', true),
  ('cash_registers.create', 'Cash Registers', 'create', 'Open cash registers', true),
  ('cash_registers.update', 'Cash Registers', 'update', 'Close cash registers', true),
  ('cash_registers.approve', 'Cash Registers', 'approve', 'Approve cash register adjustments', true),
  -- Finance
  ('finance.view', 'Finance', 'view', 'View financial data', true),
  ('finance.create', 'Finance', 'create', 'Create financial transactions', true),
  ('finance.update', 'Finance', 'update', 'Update financial transactions', true),
  ('finance.delete', 'Finance', 'delete', 'Delete financial transactions', true),
  ('finance.approve', 'Finance', 'approve', 'Approve financial transactions', true),
  ('finance.export', 'Finance', 'export', 'Export financial reports', true),
  -- Accounting
  ('accounting.view', 'Accounting', 'view', 'View accounting', true),
  ('accounting.create', 'Accounting', 'create', 'Create journal entries', true),
  ('accounting.update', 'Accounting', 'update', 'Update accounting', true),
  ('accounting.approve', 'Accounting', 'approve', 'Approve journal entries', true),
  ('accounting.export', 'Accounting', 'export', 'Export accounting data', true),
  -- Employees
  ('employees.view', 'Employees', 'view', 'View employees', true),
  ('employees.create', 'Employees', 'create', 'Create employees', true),
  ('employees.update', 'Employees', 'update', 'Update employees', true),
  ('employees.delete', 'Employees', 'delete', 'Delete employees', true),
  ('employees.view_salary', 'Employees', 'view', 'View employee salaries', true),
  -- Suppliers
  ('suppliers.view', 'Suppliers', 'view', 'View suppliers', true),
  ('suppliers.create', 'Suppliers', 'create', 'Create suppliers', true),
  ('suppliers.update', 'Suppliers', 'update', 'Update suppliers', true),
  ('suppliers.delete', 'Suppliers', 'delete', 'Delete suppliers', true),
  -- Purchases
  ('purchases.view', 'Purchases', 'view', 'View purchases', true),
  ('purchases.create', 'Purchases', 'create', 'Create purchase orders', true),
  ('purchases.update', 'Purchases', 'update', 'Update purchase orders', true),
  ('purchases.delete', 'Purchases', 'delete', 'Delete purchase orders', true),
  ('purchases.approve', 'Purchases', 'approve', 'Approve purchase orders', true),
  -- Reports
  ('reports.view', 'Reports', 'view', 'View reports', true),
  ('reports.export', 'Reports', 'export', 'Export reports', true),
  -- Documents
  ('documents.view', 'Documents', 'view', 'View documents', true),
  ('documents.create', 'Documents', 'create', 'Create documents', true),
  ('documents.update', 'Documents', 'update', 'Update documents', true),
  ('documents.delete', 'Documents', 'delete', 'Delete documents', true),
  ('documents.export', 'Documents', 'export', 'Export documents', true),
  -- Settings
  ('settings.view', 'Settings', 'view', 'View settings', true),
  ('settings.update', 'Settings', 'update', 'Update settings', true),
  -- Audit Logs
  ('audit_logs.view', 'Audit Logs', 'view', 'View audit logs', true),
  ('audit_logs.export', 'Audit Logs', 'export', 'Export audit logs', true)
ON CONFLICT (code) DO NOTHING;

-- =====================================================
-- STEP 9: Revoke excess privileges from anon/authenticated
-- =====================================================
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