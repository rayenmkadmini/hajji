# Database Migrations: Hajji Showroom ERP

This document outlines the migration sequence and structure for the Supabase PostgreSQL database.

## Migration Files Sequence

1. `20261212000000_initial_schema.sql`: Core roles, permissions, profiles, branches, warehouses, and categories.
2. `20261212000001_inventory.sql`: Brands, products, variants, stocks, and stock movements.
3. `20261212000002_crm_loyalty.sql`: Customers, loyalty accounts, NFC cards, QR credentials, and loyalty transactions.
4. `20261212000003_sales_pos.sql`: Cash registers, sales, sale items, and payments.
5. `20261212000004_finance_hr.sql`: Financial accounts, journal entries, journal lines, and employees.
6. `20261212000005_audit_sync.sql`: Audit logs and offline synchronization queue.

## Execution Workflow
To apply local migrations using the Supabase CLI:
```bash
supabase start
supabase db reset
```
