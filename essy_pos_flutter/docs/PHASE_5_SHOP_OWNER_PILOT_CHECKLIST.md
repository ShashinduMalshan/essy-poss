# Essy POS — Shop Owner Pilot Operational Checklist

**Version:** `1.0.0+1` (Offline-First Controlled Pilot)  
**Timezone & Currency:** `Asia/Colombo` (`UTC+05:30`) • Sri Lankan Rupees (`LKR`)

---

## Offline vs. Internet Matrix

- **100% Offline (No Internet Required):** Owner onboarding, PIN login & lock, cashier switching, product & category management, opening stock, receiving stock, stock adjustments, stock history, fast cash billing, change calculation, receipt viewing, sales history, and **Local Encrypted Backup & Restore**.
- **Requires Internet (Optional / Manual):** Copying a saved `.essybackup` file off the phone via WhatsApp, Email, or Google Drive for off-device safekeeping.

---

## 1. First-Time Setup & Onboarding
- [ ] Install the approved Essy POS APK on a charged Android phone (`>= 4 GB RAM` recommended for pilot).
- [ ] Complete **Step 1 (Owner Account):** Enter Owner Name and a private 4–6 digit PIN (never share the Owner PIN with cashiers).
- [ ] Complete **Step 2 (Shop Information):** Enter Shop Name and optional contact number.
- [ ] Confirm **More → Shop Settings** has the desired inactivity auto-lock timeout (default: 5 minutes).
- [ ] Select your preferred language in **More** (`English`, `සිංහල`, or `தமிழ்`).

## 2. Staff & Cashier Setup
- [ ] Open **More → Manage Cashiers** (Owner-only).
- [ ] Add each cashier with their own unique PIN and role (`Cashier` or `Manager`).
- [ ] Confirm cashiers can bill on **Sell** and view their own receipts, while **Manage Cashiers**, **Shop Settings**, and **Backup & Restore** remain restricted to the Owner.

## 3. Products & Opening Stock
- [ ] Open **Products** → add categories (e.g., Rice & Pulses, Dairy, Spices) and products with exact LKR selling prices, units (`pcs`, `pack`, `kg`, `g`, `L`, `mL`), optional barcodes, and minimum stock alerts.
- [ ] Enter accurate opening stock quantities when registering each product.

## 4. Daily Stock Operations
- [ ] **Receiving Supplier Stock:** Open **Stock → Receive Stock**, select the product, enter received quantity and optional supplier invoice/note, and tap **Save Ledger**.
- [ ] **Damaged / Expired / Count Adjustments:** Open **Stock → Stock Adjustment**, choose the exact type (`Damaged Goods`, `Expired Goods`, `Manual Adjustment In/Out`), enter quantity and reason, and tap **Save Ledger**.
- [ ] **Audit Stock Movements:** Open the clock icon in **Stock** to review chronological **Stock Movement History** (cannot be edited or deleted).

## 5. Fast Counter Billing (Works in Airplane Mode)
- [ ] On **Sell**, tap items (or search by name/barcode) to add to cart; adjust quantities directly on the card or in **Current Bill**.
- [ ] Watch for red **NOT ENOUGH STOCK** warnings in the cart before checkout.
- [ ] Tap **Proceed to Payment**, enter cash received (or tap quick notes `Rs. 500`, `Rs. 1,000`, `Rs. 2,000`, `Rs. 5,000`, or `Exact`), verify **Change Due**, and tap **Complete Sale**.
- [ ] Review the receipt and tap **+ Next Customer** to return immediately to the Sell catalog.
- [ ] Lock the counter via the top-right lock icon whenever stepping away.

## 6. Daily Closing & Mandatory Pilot Backup Procedure
- [ ] Open **Sales** to review today's receipts and reconcile physical cash drawer against recorded cash totals.
- [ ] Open **More → Local Backup and Restore**.
- [ ] Toggle **Protect backup with passphrase** ON, enter a strong passphrase you have safely recorded offline (lost passphrases cannot be recovered), and tap **Create backup**.
- [ ] Save the `.essybackup` file to `Downloads` (wait ~20 seconds while AES-256-GCM encryption completes).
- [ ] **Off-Device Copy (Manual Pilot Step):** Copy the `.essybackup` file off the phone at the end of every business day (to a USB drive, another family phone, or cloud storage).
- [ ] **Weekly Verification:** Use **Select Backup File** → enter passphrase → confirm **SHA-256 & Schema Verified** preview appears → tap **Cancel** (do not overwrite live data).

## 7. Device Loss or Replacement Recovery Procedure
1. Install Essy POS on the replacement Android phone.
2. Complete temporary Owner onboarding so you can access **More → Local Backup and Restore**.
3. Copy your latest `.essybackup` file onto the new phone's `Downloads` folder.
4. Tap **Select Backup File**, choose the backup, enter your backup passphrase, verify the Shop Name, Date, and Record Count, then confirm **Replace local data**.
5. Sign in with your original Shop Owner PIN and verify **Products**, **Stock**, and **Sales** match your last closing.
