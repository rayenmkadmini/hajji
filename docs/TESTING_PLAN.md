# Testing Plan: Hajji Showroom ERP

## 1. Unit Testing
- **Pricing & Discounts:** Validate calculation of taxes, percentage/fixed discounts, and wholesale pricing tiers.
- **Stock Calculations:** Verify available vs. reserved stock formulas and low-stock threshold triggers.
- **Loyalty Points:** Test point earning ratios per currency spent and tier-based multipliers.
- **Financial Balances:** Verify double-entry journal balance equations (Total Debits = Total Credits).

## 2. Integration Tests
- **Sale to Inventory:** Verify that completing a POS sale atomically decrements inventory stock and creates stock movement ledger entries.
- **Sale to Finance:** Verify that POS transactions correctly generate journal entries and update cash register floats.
- **Purchase Receiving:** Verify that confirming a purchase order updates warehouse stock levels and supplier payables.

## 3. End-to-End (E2E) & Hardware Tests
- **POS Checkout Flow:** Test product scanning via barcode, customer assignment via NFC/QR, payment splitting, and receipt generation.
- **Offline Synchronization:** Simulate network disconnection during POS sale creation, verify local SQLite queueing, and test automatic reconciliation upon reconnection.
- **Hardware Integration:** Validate USB NFC reader detection, barcode scanner wedge input, and ESC/POS printer output formatting.
