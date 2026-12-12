# Implementation Roadmap: Hajji Showroom ERP

## Phase 0 — Repository Audit and Discovery (Completed)
- Inspect workspace and verify environment.
- Establish architectural blueprints and documentation suite.

## Phase 1 — Architecture and Database Design
- Initialize Next.js project structure, Tailwind CSS, TypeScript, and Supabase client configuration.
- Write comprehensive Supabase SQL migrations for all tables, indexes, triggers, and RLS policies.
- Configure i18n support (Arabic RTL, French, English).

## Phase 2 — Authentication and Permissions
- Implement Supabase Auth integration (login, logout, password reset, session management).
- Build Role-Based Access Control (RBAC) middleware and permission guards.
- Create user management UI for administrators.

## Phase 3 — Product and Inventory Management
- Build product catalog CRUD, categories, brands, variants, SKUs, and barcodes.
- Implement stock management per warehouse, stock movements, and low-stock alerts.
- Build inventory adjustment and stock transfer workflows.

## Phase 4 — Suppliers and Procurement
- Implement supplier management database and UI.
- Build purchase orders, goods receiving, and supplier payment tracking.

## Phase 5 — Sales and POS
- Build high-speed Point of Sale (POS) interface with barcode scanner support.
- Implement cart management, discounts, payment splitting, and receipt generation.
- Ensure strict transactional stock deduction and audit logging.

## Phase 6 — Finance and Accounting
- Build financial accounts, double-entry journal ledger, expense tracking, and cash register management.
- Implement daily cash closing reports and profit & loss calculation.

## Phase 7 — Customer CRM
- Build customer registration, profiles, purchase history, and segmentation.
- Implement search by phone, name, NFC, and QR.

## Phase 8 — NFC and QR Loyalty
- Implement customer loyalty points calculation, tiers (Standard, Silver, Gold, VIP), and rewards.
- Integrate USB NFC card reader handlers and QR token generation/scanning.

## Phase 9 — Employees and HR
- Build employee profiles, attendance tracking, scheduling, and salary/commission management.

## Phase 10 — Documents and Reporting
- Implement PDF invoice generation, delivery notes, quotations, and Excel export tools.
- Build executive Business Intelligence dashboard with real-time metrics.

## Phase 11 — E-Commerce Website
- Build customer-facing storefront (catalog, cart, checkout, order tracking) synchronized with ERP inventory.

## Phase 12 — Windows Desktop Application
- Set up Tauri application wrapper for Windows 10/11.
- Package local SQLite database and native hardware integration plugins (barcodes, NFC, receipt printers).

## Phase 13 — Offline Database and Synchronization
- Implement offline transaction queueing, idempotency keys, and background synchronization engine.

## Phase 14 — Security Hardening
- Conduct security audits, RLS policy verification, rate limiting, and dependency vulnerability checks.

## Phase 15 — Full Testing and QA
- Execute unit tests, integration tests, E2E tests, and hardware integration tests.

## Phase 16 — Deployment and Documentation
- Configure Docker / Coolify deployment pipelines, automated backups, and complete user/admin manuals.
