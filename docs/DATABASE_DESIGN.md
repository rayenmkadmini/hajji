# Database Design: Hajji Showroom ERP

## 1. Relational Schema Architecture

The database is designed in normalized PostgreSQL (3NF), optimized for transactional integrity (ACID), high-speed POS queries, and comprehensive audit trails.

---

## 2. Core Tables & Schemas

### A. Users, Roles & Permissions
- **`roles`**: `id`, `name`, `description`, `created_at`
- **`permissions`**: `id`, `code`, `module`, `description`
- **`role_permissions`**: `role_id`, `permission_id`
- **`profiles`** (extends Supabase auth.users): `id` (references auth.users), `full_name`, `email`, `phone`, `role_id`, `branch_id`, `is_active`, `created_at`, `updated_at`

### B. Branches & Warehouses
- **`branches`**: `id`, `name`, `code`, `address`, `phone`, `is_active`, `created_at`
- **`warehouses`**: `id`, `branch_id`, `name`, `code`, `is_default`, `created_at`

### C. Inventory Management
- **`categories`**: `id`, `name_ar`, `name_fr`, `name_en`, `slug`, `parent_id`, `created_at`
- **`brands`**: `id`, `name`, `logo_url`, `created_at`
- **`products`**: `id`, `sku`, `barcode`, `name_ar`, `name_fr`, `name_en`, `category_id`, `brand_id`, `cost_price`, `selling_price`, `wholesale_price`, `min_stock`, `image_url`, `is_active`, `created_at`, `updated_at`
- **`product_variants`**: `id`, `product_id`, `sku`, `barcode`, `attribute_name`, `attribute_value`, `cost_price`, `selling_price`, `created_at`
- **`inventory_stocks`**: `id`, `warehouse_id`, `product_id`, `variant_id`, `quantity`, `reserved_quantity`, `updated_at`
- **`stock_movements`**: `id`, `warehouse_id`, `product_id`, `variant_id`, `type` (purchase, sale, adjustment, return, transfer), `quantity`, `reference_id`, `user_id`, `notes`, `created_at`

### D. Customers, CRM & Loyalty
- **`customers`**: `id`, `customer_number`, `full_name`, `phone`, `email`, `address`, `customer_type` (retail, wholesale), `created_at`, `updated_at`
- **`loyalty_accounts`**: `id`, `customer_id`, `points_balance`, `membership_tier` (standard, silver, gold, vip), `total_spent`, `created_at`, `updated_at`
- **`nfc_cards`**: `id`, `customer_id`, `card_uid`, `status` (active, blocked, expired), `issued_at`, `last_used_at`
- **`qr_credentials`**: `id`, `customer_id`, `qr_token`, `expires_at`, `is_active`, `created_at`
- **`loyalty_transactions`**: `id`, `loyalty_account_id`, `type` (earn, redeem, adjustment), `points`, `reference_id`, `user_id`, `created_at`

### E. Sales, POS & Invoicing
- **`cash_registers`**: `id`, `branch_id`, `name`, `status` (open, closed), `opened_by`, `closed_by`, `opening_float`, `closing_cash`, `opened_at`, `closed_at`
- **`sales`**: `id`, `receipt_number`, `branch_id`, `warehouse_id`, `customer_id`, `user_id`, `register_id`, `subtotal`, `discount_amount`, `tax_amount`, `total_amount`, `payment_status` (paid, partial, unpaid), `sale_status` (completed, cancelled, refunded), `created_at`
- **`sale_items`**: `id`, `sale_id`, `product_id`, `variant_id`, `quantity`, `unit_price`, `discount`, `total_price`, `created_at`
- **`payments`**: `id`, `sale_id`, `customer_id`, `method` (cash, card, transfer, credit), `amount`, `reference_number`, `user_id`, `created_at`
- **`invoices`**: `id`, `invoice_number`, `sale_id`, `customer_id`, `issue_date`, `due_date`, `subtotal`, `tax`, `total`, `pdf_url`, `created_at`

### F. Finance & Accounting
- **`financial_accounts`**: `id`, `name`, `type` (asset, liability, equity, revenue, expense), `balance`, `created_at`
- **`journal_entries`**: `id`, `reference_type`, `reference_id`, `description`, `posted_date`, `created_by`, `created_at`
- **`journal_lines`**: `id`, `journal_entry_id`, `account_id`, `debit`, `credit`, `created_at`
- **`expenses`**: `id`, `branch_id`, `category`, `amount`, `payment_method`, `payee`, `receipt_url`, `notes`, `user_id`, `created_at`

### G. Suppliers & Procurement
- **`suppliers`**: `id`, `name`, `contact_person`, `phone`, `email`, `address`, `tax_number`, `created_at`
- **`purchase_orders`**: `id`, `supplier_id`, `warehouse_id`, `status` (draft, ordered, received, cancelled), `total_amount`, `expected_date`, `created_by`, `created_at`
- **`purchase_items`**: `id`, `purchase_order_id`, `product_id`, `quantity_ordered`, `quantity_received`, `unit_cost`, `total_cost`, `created_at`

### H. Employees & HR
- **`employees`**: `id`, `user_id`, `branch_id`, `employee_number`, `full_name`, `position`, `phone`, `hire_date`, `base_salary`, `commission_rate`, `is_active`, `created_at`
- **`attendance`**: `id`, `employee_id`, `date`, `clock_in`, `clock_out`, `status` (present, absent, late, leave), `created_at`
- **`salaries`**: `id`, `employee_id`, `month`, `year`, `base_amount`, `commission_amount`, `deductions`, `net_amount`, `status` (pending, paid), `paid_at`, `created_at`

### I. System Audit & Synchronization
- **`audit_logs`**: `id`, `user_id`, `action`, `table_name`, `record_id`, `old_data`, `new_data`, `ip_address`, `created_at`
- **`sync_queue`**: `id`, `device_id`, `operation`, `payload`, `status` (pending, synced, conflict, failed), `error_message`, `created_at`, `synced_at`

---

## 3. Row Level Security (RLS) & Constraints

- All tables have RLS enabled.
- Foreign keys enforce cascading or restricting deletes appropriately (e.g., preventing deletion of products with existing sale items or stock movements).
- Immutable financial ledger entries enforced via database triggers blocking UPDATE or DELETE on `journal_entries` and `journal_lines`.
