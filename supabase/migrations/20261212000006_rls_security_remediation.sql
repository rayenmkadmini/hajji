-- PHASE 1 SECURITY REMEDIATION
-- Enable RLS on disabled tables, implement policies, restrict privileges

-- =====================================================
-- STEP 1: Enable RLS on 6 previously disabled tables
-- =====================================================
-- Note: branches, categories, warehouses now enabled in initial migration
-- Remaining tables to enable: permissions, profiles, role_permissions
ALTER TABLE permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE role_permissions ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- STEP 2: Revoke excessive privileges from anon and authenticated
-- =====================================================
-- Revoke all privileges on all business tables from anon and authenticated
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

-- =====================================================
-- STEP 3: Helper function to get current user's profile
-- =====================================================
CREATE OR REPLACE FUNCTION get_current_user_profile()
RETURNS TABLE (id uuid, role_id uuid, branch_id uuid, is_active boolean)
LANGUAGE sql STABLE SECURITY DEFINER
AS $$
  SELECT p.id, p.role_id, p.branch_id, p.is_active
  FROM profiles p
  WHERE p.id = auth.uid()
  LIMIT 1;
$$;

-- =====================================================
-- STEP 4: RLS Policies - Identity & Access Control
-- =====================================================

-- Roles: Users can view roles they have access to
CREATE POLICY "Users can view their roles" ON roles
  FOR SELECT USING (
    auth.role() = 'authenticated'
  );

-- Permissions: Users can view permissions they have access to
CREATE POLICY "Users can view their permissions" ON permissions
  FOR SELECT USING (
    auth.role() = 'authenticated'
  );

-- Role Permissions: Users can view role permissions they have access to
CREATE POLICY "Users can view role permissions" ON role_permissions
  FOR SELECT USING (
    auth.role() = 'authenticated'
  );

-- Profiles: Users can view their own profile, admins can view all
CREATE POLICY "Users can view their own profile" ON profiles
  FOR SELECT USING (
    auth.uid() = id
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
      )
    )
  );

CREATE POLICY "Users can update their own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- =====================================================
-- STEP 5: RLS Policies - Branches & Warehouses
-- =====================================================

-- Branches: Users can view their branch and admins can view all
CREATE POLICY "Users can view their branch" ON branches
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND (
        p.branch_id = branches.id
        OR p.role_id IN (
          SELECT r.id FROM roles r
          WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
        )
      )
    )
  );

-- Warehouses: Users can view warehouses in their branch
CREATE POLICY "Users can view warehouses in their branch" ON warehouses
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND (
        p.branch_id = warehouses.branch_id
        OR p.role_id IN (
          SELECT r.id FROM roles r
          WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
        )
      )
    )
  );

-- =====================================================
-- STEP 6: RLS Policies - Inventory Management
-- =====================================================

-- Categories: All authenticated users can view
CREATE POLICY "Authenticated users can view categories" ON categories
  FOR SELECT USING (auth.role() = 'authenticated');

-- Brands: All authenticated users can view
CREATE POLICY "Authenticated users can view brands" ON brands
  FOR SELECT USING (auth.role() = 'authenticated');

-- Products: All authenticated users can view
CREATE POLICY "Authenticated users can view products" ON products
  FOR SELECT USING (auth.role() = 'authenticated');

-- Product Variants: All authenticated users can view
CREATE POLICY "Authenticated users can view product variants" ON product_variants
  FOR SELECT USING (auth.role() = 'authenticated');

-- Inventory Stocks: Users can view stock in their branch's warehouses
CREATE POLICY "Users can view inventory in their branch" ON inventory_stocks
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM profiles p
      JOIN warehouses w ON w.branch_id = p.branch_id
      WHERE p.id = auth.uid()
      AND w.id = inventory_stocks.warehouse_id
    )
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
      )
    )
  );

-- Stock Movements: Users can view movements in their branch
CREATE POLICY "Users can view stock movements in their branch" ON stock_movements
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM profiles p
      JOIN warehouses w ON w.branch_id = p.branch_id
      WHERE p.id = auth.uid()
      AND w.id = stock_movements.warehouse_id
    )
    OR EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role_id IN (
        SELECT r.id FROM roles r
        WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
      )
    )
  );

-- =====================================================
-- STEP 7: RLS Policies - Customers & CRM
-- =====================================================

-- Customers: All authenticated users can view
CREATE POLICY "Authenticated users can view customers" ON customers
  FOR SELECT USING (auth.role() = 'authenticated');

-- Loyalty Accounts: All authenticated users can view
CREATE POLICY "Authenticated users can view loyalty accounts" ON loyalty_accounts
  FOR SELECT USING (auth.role() = 'authenticated');

-- NFC Cards: All authenticated users can view
CREATE POLICY "Authenticated users can view NFC cards" ON nfc_cards
  FOR SELECT USING (auth.role() = 'authenticated');

-- QR Credentials: All authenticated users can view
CREATE POLICY "Authenticated users can view QR credentials" ON qr_credentials
  FOR SELECT USING (auth.role() = 'authenticated');

-- Loyalty Transactions: All authenticated users can view (append-only ledger)
CREATE POLICY "Authenticated users can view loyalty transactions" ON loyalty_transactions
  FOR SELECT USING (auth.role() = 'authenticated');

-- =====================================================
-- STEP 8: RLS Policies - Sales & POS
-- =====================================================

-- Cash Registers: Users can view registers in their branch
CREATE POLICY "Users can view cash registers in their branch" ON cash_registers
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND (
        p.branch_id = cash_registers.branch_id
        OR p.role_id IN (
          SELECT r.id FROM roles r
          WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
        )
      )
    )
  );

-- Sales: Users can view sales in their branch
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

-- Sale Items: Users can view sale items for sales they can see
CREATE POLICY "Users can view sale items for accessible sales" ON sale_items
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM sales s
      WHERE s.id = sale_items.sale_id
      AND (
        EXISTS (
          SELECT 1 FROM profiles p
          WHERE p.id = auth.uid()
          AND (
            p.branch_id = s.branch_id
            OR p.role_id IN (
              SELECT r.id FROM roles r
              WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
            )
          )
        )
      )
    )
  );

-- Payments: Users can view payments for sales they can see
CREATE POLICY "Users can view payments for accessible sales" ON payments
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM sales s
      WHERE s.id = payments.sale_id
      AND (
        EXISTS (
          SELECT 1 FROM profiles p
          WHERE p.id = auth.uid()
          AND (
            p.branch_id = s.branch_id
            OR p.role_id IN (
              SELECT r.id FROM roles r
              WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager')
            )
          )
        )
      )
    )
  );

-- =====================================================
-- STEP 9: RLS Policies - Finance & Accounting
-- =====================================================

-- Financial Accounts: Only finance managers and admins can view
CREATE POLICY "Finance managers can view financial accounts" ON financial_accounts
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

-- Journal Entries: Only finance managers and admins can view (immutable)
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

-- Journal Lines: Only finance managers and admins can view (immutable)
CREATE POLICY "Finance managers can view journal lines" ON journal_lines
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

-- =====================================================
-- STEP 10: RLS Policies - Employees & HR
-- =====================================================

-- Employees: Users can view employees in their branch, HR managers can view all
CREATE POLICY "Users can view employees in their branch" ON employees
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND (
        p.branch_id = employees.branch_id
        OR p.role_id IN (
          SELECT r.id FROM roles r
          WHERE r.name IN ('Super Administrator', 'Business Owner', 'General Manager', 'HR Manager')
        )
      )
    )
  );

-- =====================================================
-- STEP 11: RLS Policies - Audit & Sync
-- =====================================================

-- Audit Logs: Only admins can view
CREATE POLICY "Admins can view audit logs" ON audit_logs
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

-- Sync Queue: Only admins can view
CREATE POLICY "Admins can view sync queue" ON sync_queue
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

-- =====================================================
-- STEP 12: Add Indexes on Foreign Keys
-- =====================================================
CREATE INDEX IF NOT EXISTS idx_products_category_id ON products(category_id);
CREATE INDEX IF NOT EXISTS idx_products_brand_id ON products(brand_id);
CREATE INDEX IF NOT EXISTS idx_product_variants_product_id ON product_variants(product_id);
CREATE INDEX IF NOT EXISTS idx_inventory_stocks_warehouse_id ON inventory_stocks(warehouse_id);
CREATE INDEX IF NOT EXISTS idx_inventory_stocks_product_id ON inventory_stocks(product_id);
CREATE INDEX IF NOT EXISTS idx_inventory_stocks_variant_id ON inventory_stocks(variant_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_warehouse_id ON stock_movements(warehouse_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_product_id ON stock_movements(product_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_variant_id ON stock_movements(variant_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_user_id ON stock_movements(user_id);
CREATE INDEX IF NOT EXISTS idx_customers_customer_number ON customers(customer_number);
CREATE INDEX IF NOT EXISTS idx_loyalty_accounts_customer_id ON loyalty_accounts(customer_id);
CREATE INDEX IF NOT EXISTS idx_nfc_cards_customer_id ON nfc_cards(customer_id);
CREATE INDEX IF NOT EXISTS idx_nfc_cards_card_uid ON nfc_cards(card_uid);
CREATE INDEX IF NOT EXISTS idx_qr_credentials_customer_id ON qr_credentials(customer_id);
CREATE INDEX IF NOT EXISTS idx_qr_credentials_qr_token ON qr_credentials(qr_token);
CREATE INDEX IF NOT EXISTS idx_loyalty_transactions_loyalty_account_id ON loyalty_transactions(loyalty_account_id);
CREATE INDEX IF NOT EXISTS idx_loyalty_transactions_user_id ON loyalty_transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_cash_registers_branch_id ON cash_registers(branch_id);
CREATE INDEX IF NOT EXISTS idx_cash_registers_opened_by ON cash_registers(opened_by);
CREATE INDEX IF NOT EXISTS idx_sales_branch_id ON sales(branch_id);
CREATE INDEX IF NOT EXISTS idx_sales_warehouse_id ON sales(warehouse_id);
CREATE INDEX IF NOT EXISTS idx_sales_customer_id ON sales(customer_id);
CREATE INDEX IF NOT EXISTS idx_sales_user_id ON sales(user_id);
CREATE INDEX IF NOT EXISTS idx_sales_register_id ON sales(register_id);
CREATE INDEX IF NOT EXISTS idx_sale_items_sale_id ON sale_items(sale_id);
CREATE INDEX IF NOT EXISTS idx_sale_items_product_id ON sale_items(product_id);
CREATE INDEX IF NOT EXISTS idx_sale_items_variant_id ON sale_items(variant_id);
CREATE INDEX IF NOT EXISTS idx_payments_sale_id ON payments(sale_id);
CREATE INDEX IF NOT EXISTS idx_payments_customer_id ON payments(customer_id);
CREATE INDEX IF NOT EXISTS idx_payments_user_id ON payments(user_id);
CREATE INDEX IF NOT EXISTS idx_employees_branch_id ON employees(branch_id);
CREATE INDEX IF NOT EXISTS idx_employees_user_id ON employees(user_id);
CREATE INDEX IF NOT EXISTS idx_journal_entries_created_by ON journal_entries(created_by);
CREATE INDEX IF NOT EXISTS idx_journal_lines_journal_entry_id ON journal_lines(journal_entry_id);
CREATE INDEX IF NOT EXISTS idx_journal_lines_account_id ON journal_lines(account_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_table_name ON audit_logs(table_name);
CREATE INDEX IF NOT EXISTS idx_audit_logs_record_id ON audit_logs(record_id);
CREATE INDEX IF NOT EXISTS idx_profiles_role_id ON profiles(role_id);
CREATE INDEX IF NOT EXISTS idx_warehouses_branch_id ON warehouses(branch_id);
CREATE INDEX IF NOT EXISTS idx_categories_parent_id ON categories(parent_id);
CREATE INDEX IF NOT EXISTS idx_roles_name ON roles(name);
CREATE INDEX IF NOT EXISTS idx_products_sku ON products(sku);
CREATE INDEX IF NOT EXISTS idx_products_barcode ON products(barcode);
CREATE INDEX IF NOT EXISTS idx_product_variants_sku ON product_variants(sku);
CREATE INDEX IF NOT EXISTS idx_product_variants_barcode ON product_variants(barcode);
CREATE INDEX IF NOT EXISTS idx_customers_phone ON customers(phone);
CREATE INDEX IF NOT EXISTS idx_customers_email ON customers(email);
CREATE INDEX IF NOT EXISTS idx_employees_employee_number ON employees(employee_number);
CREATE INDEX IF NOT EXISTS idx_sales_receipt_number ON sales(receipt_number);
CREATE INDEX IF NOT EXISTS idx_sales_created_at ON sales(created_at);
CREATE INDEX IF NOT EXISTS idx_cash_registers_status ON cash_registers(status);
CREATE INDEX IF NOT EXISTS idx_inventory_stocks_quantity ON inventory_stocks(quantity);
CREATE INDEX IF NOT EXISTS idx_stock_movements_type ON stock_movements(type);
CREATE INDEX IF NOT EXISTS idx_stock_movements_created_at ON stock_movements(created_at);
CREATE INDEX IF NOT EXISTS idx_loyalty_transactions_type ON loyalty_transactions(type);
CREATE INDEX IF NOT EXISTS idx_loyalty_transactions_created_at ON loyalty_transactions(created_at);
CREATE INDEX IF NOT EXISTS idx_audit_logs_created_at ON audit_logs(created_at);
CREATE INDEX IF NOT EXISTS idx_sync_queue_status ON sync_queue(status);
CREATE INDEX IF NOT EXISTS idx_sync_queue_device_id ON sync_queue(device_id);
CREATE INDEX IF NOT EXISTS idx_sync_queue_created_at ON sync_queue(created_at);
