# System Architecture: Hajji Showroom ERP

## 1. Architectural Overview

The **Hajji Showroom ERP** is architected as an enterprise-grade, high-availability, hybrid offline-first business management ecosystem. It bridges cloud-based centralized administration with local desktop resilience for high-speed Point of Sale (POS) operations.

```
┌─────────────────────────────────────────────────────────────────┐
│                       HAJJI SHOWROOM ERP                        │
└─────────────────────────────────────────────────────────────────┘
        │                                  │
        ├──────────────────────────────────┼──────────────────────────────────┐
        ▼                                  ▼                                  ▼
┌──────────────────────┐          ┌──────────────────────┐          ┌──────────────────────┐
│  Web Application     │          │ Windows Desktop App  │          │ E-Commerce Storefront│
│  (Next.js / Vercel)  │          │ (Tauri + React/TS)   │          │ (Next.js / SSR)      │
└──────────────────────┘          └──────────────────────┘          └──────────────────────┘
        │                                  │                                  │
        └──────────────────┬───────────────┴──────────────────────────────────┘
                           ▼
        ┌──────────────────────────────────────┐
        │       Central Supabase Backend       │
        │    (PostgreSQL + RLS + Auth + Edge)  │
        └──────────────────────────────────────┘
                           │
        ┌──────────────────┴──────────────────┐
        ▼                                     ▼
┌──────────────────────┐              ┌──────────────────────┐
│ Cloud Storage (Docs) │              │ Local SQLite (Offline│
│                      │              │ POS Sync Queue)      │
└──────────────────────┘              └──────────────────────┘
```

---

## 2. Core Components

### A. Backend & Database Layer (Supabase / PostgreSQL)
- **PostgreSQL Database:** Primary source of truth hosted on Supabase, featuring strict relational integrity, foreign key constraints, triggers, and automated backups.
- **Row Level Security (RLS):** Granular security policies ensuring users access data strictly according to their assigned roles and branch permissions.
- **Supabase Auth:** JWT-based authentication supporting session management, multi-factor authentication (MFA) for privileged accounts, and secure password policies.
- **Storage Buckets:** Secure object storage for product images, employee documents, invoice PDFs, and scanned receipts.

### B. Web Application & ERP Dashboard (Next.js)
- **Framework:** Next.js (App Router, TypeScript, Tailwind CSS).
- **Target Users:** Business Owners, General Managers, Accountants, Inventory Managers, HR Managers, and E-Commerce Administrators.
- **Internationalization (i18n):** Full support for Arabic (with RTL layout), French, and English.
- **Modules:** Complete dashboards, financial reporting, inventory control, procurement, CRM, HR, audit logs, and system settings.

### C. Windows Desktop Application (Tauri + React)
- **Framework:** Tauri (Rust core + web frontend).
- **Target Environment:** Windows 10/11 POS terminals and administrative workstations.
- **Offline-First Engine:** Embedded SQLite database (`better-sqlite3` or Rust SQLite wrapper) for instantaneous offline lookups and transaction queuing.
- **Hardware Integration:** Native Rust plugins interfacing with USB barcode scanners, PC/SC NFC card readers, ESC/POS thermal receipt printers, and cash drawers.
- **Sync Engine:** Background synchronization worker handling idempotent transaction pushing, conflict resolution, and ledger reconciliation upon network reconnection.

### D. E-Commerce Storefront (Next.js)
- **Customer-Facing Portal:** Catalog browsing, advanced search, cart management, checkout, order tracking, and customer loyalty dashboard.
- **ERP Integration:** Real-time stock synchronization and order ingestion directly into the central ERP database.

---

## 3. Communication & Security Protocols

- **Transport Security:** TLS 1.3 enforced for all cloud API requests.
- **Idempotency:** All POS and financial transactions utilize unique UUID idempotency keys to prevent duplicate entries during network retries.
- **Audit Logging:** Database triggers automatically log all mutations to critical tables (sales, inventory adjustments, financial journal entries, user role changes) into an immutable audit table.
