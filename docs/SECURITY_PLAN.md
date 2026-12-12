# Security Plan: Hajji Showroom ERP

## 1. Authentication & Session Security
- **Supabase Auth:** Secure token-based authentication using HTTP-only cookies and JWT validation.
- **Multi-Factor Authentication (MFA):** Enforced for Super Administrators and Business Owners.
- **Session Timeout & Revocation:** Configurable session expiration and instant token revocation via Supabase admin APIs.

## 2. Authorization & Row Level Security (RLS)
- **Database-Level Enforced RLS:** All PostgreSQL tables enforce RLS policies restricting branch-level and role-level data access.
- **Server-Side Verification:** API routes and server actions re-verify user permissions independently of frontend UI state.
- **Principle of Least Privilege:** Cashiers and operational staff possess restricted access strictly scoped to POS and customer lookup.

## 3. Data Protection & NFC/QR Security
- **NFC Tokenization:** Zero personal information or sensitive credentials stored directly on NFC card UIDs. Cards map to secure backend customer IDs.
- **QR Signatures:** QR codes utilize cryptographic time-sensitive signed tokens to prevent spoofing and replay attacks.
- **Data Encryption:** TLS 1.3 in transit; Supabase encrypted storage at rest.

## 4. Audit Logging & Financial Integrity
- **Immutable Financial Ledgers:** Database triggers prevent UPDATE or DELETE operations on posted journal entries and financial ledgers.
- **Comprehensive Audit Trail:** All critical database mutations automatically generate records in `audit_logs` tracking user ID, IP address, action, and diff data.
