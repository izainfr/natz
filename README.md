# ATZ ELECTRONICS V3.1 Cloud Edition — deployment candidate

This is a Cloudflare Workers + D1 conversion of the ATZ repair-shop starter. It is designed to be deployed online; the Windows 11 PC is only a browser client. The database and API run in Cloudflare's cloud environment.

## Included

- Responsive professional service-desk interface for desktop and mobile
- Cloudflare Worker API and D1 SQLite-compatible database
- One-time owner bootstrap protected by a deployment secret
- PBKDF2-HMAC-SHA256 password hashing (210,000 iterations), server-side opaque sessions, Secure/HttpOnly/SameSite cookies
- Owner, manager, receptionist, technician and accountant roles with API-side permission checks
- Customer directory and repair intake
- Database-backed unique ticket counter
- Controlled job status transitions and status history
- Payment ledger with unique idempotency keys, overpayment protection and delivery-balance check
- Expenses, payment reversal entries with audit trail, and dashboard totals
- Parts list, manual stock adjustments with a movement ledger, and reorder indicators
- WhatsApp `wa.me` links with editable prepared messages and notification initiation log
- Printable job receipt / browser Save as PDF
- Age tracking, 30+ day manager review flags, and configurable uncollected-device policy (default: custom pending)
- Staff account creation/deactivation/password reset endpoint, audit log and shop settings

## Important status

This is a substantially expanded cloud deployment candidate, **not a certified production ERP**. The code has not been deployed to a Cloudflare account or penetration-tested. Before live customer data is entered, complete the acceptance tests and security review below. No application can be called fully production-ready merely because its files have been generated.

Known limitations in this release:

- Cloudflare D1 is SQLite-compatible, not PostgreSQL. This package uses a fresh D1 schema; it does not automatically import the old PostgreSQL database.
- Inventory item creation, stock adjustments and reorder visibility are included; purchase orders, suppliers and job-linked part consumption UI remain future work.
- No refunds/reversals interface, warranty claim workflow, technician timesheets, pickup/delivery dispatch, customer portal, file/photo upload, e-signatures, or offline synchronization.
- WhatsApp is one-click only. It opens WhatsApp with a prefilled message; a staff member must press Send. The application records that a link was initiated, not that the message was delivered or read.
- The uncollected-device policy is deliberately `custom_pending`; age flags are informational. The system does not impose storage fees, issue legal notices, sell or dispose of devices.
- D1 free-tier quotas and service availability can affect operations. Maintain independent backups and monitor usage. Free hosting has no contractual uptime guarantee.
- The initial owner is created through a one-time protected setup request. Keep the bootstrap secret private and rotate/delete it after setup.
- This version has not been audited for local tax/accounting requirements or applicable consumer/property laws.

## Requirements

- Free Cloudflare account with Workers and D1 access
- Node.js LTS and npm on the computer used for deployment
- Cloudflare Wrangler CLI (installed by `npm install` below)
- GitHub is optional; keep the repository private if you use it

Official docs:
- Workers: https://developers.cloudflare.com/workers/
- D1: https://developers.cloudflare.com/d1/
- Static assets: https://developers.cloudflare.com/workers/static-assets/
- Wrangler: https://developers.cloudflare.com/workers/wrangler/

## Deploy to Cloudflare

1. Extract this folder on your Windows PC, e.g. `C:\ATZ-V31-Cloud`.
2. Install Node.js LTS from https://nodejs.org/ if it is not already installed.
3. Open PowerShell in the project folder and run:

   ```powershell
   npm install
   npx wrangler login
   npx wrangler d1 create atz-electronics-db
   ```

4. Wrangler prints a database ID. Open `wrangler.toml` and replace `REPLACE_WITH_D1_DATABASE_ID` with that exact ID. Do not publish the ID alongside secrets in a public repository.
5. Apply the schema:

   ```powershell
   npx wrangler d1 migrations apply atz-electronics-db --remote
   ```

6. Generate a long random bootstrap secret (at least 32 characters) and store it safely. Set it as a Worker secret:

   ```powershell
   npx wrangler secret put BOOTSTRAP_SECRET
   ```

   Paste the secret when prompted. Do not put it in `worker.js`, `wrangler.toml`, GitHub, or a screenshot.

7. Deploy:

   ```powershell
   npx wrangler deploy
   ```

   Wrangler will show your `https://atz-electronics-cloud.<your-subdomain>.workers.dev` address.

8. Create the first owner. Replace the URL, secret and example details with your own. Run in PowerShell:

   ```powershell
   $headers = @{ "x-bootstrap-secret" = "YOUR_LONG_BOOTSTRAP_SECRET" }
   $body = @{ username = "atzowner"; name = "ATZ Owner"; password = "YOUR_UNIQUE_14_PLUS_CHARACTER_PASSWORD" } | ConvertTo-Json
   Invoke-RestMethod -Method Post -Uri "https://YOUR-WORKER.workers.dev/api/setup" -Headers $headers -ContentType "application/json" -Body $body
   ```

9. Sign in at the Worker URL. After confirming owner login works, remove the bootstrap secret from the Worker settings (or rotate it to a new random value kept offline). The setup endpoint refuses to create another owner once one exists.
10. Open the site on the shop PC and phones. Add it to the phone home screen using the browser menu. All devices use the same cloud database.

## Local development

```powershell
npm install
npx wrangler d1 migrations apply atz-electronics-db --local
npm run dev
```

Local development uses a local D1 emulator; it is not the production database. For the first owner locally, set a temporary `BOOTSTRAP_SECRET` in `.dev.vars` (never commit that file) and call `/api/setup` with the matching `x-bootstrap-secret` header.

## Backups and recovery

Use Cloudflare D1 export to create a SQL export, then store it outside Cloudflare in encrypted storage. Example:

```powershell
npx wrangler d1 export atz-electronics-db --remote --output .\atz-backup.sql
```

Move the export to an encrypted external drive or encrypted cloud-storage remote. Do not commit exports to GitHub. Periodically download and test an export in a separate test database. Check the current Cloudflare D1 export/restore documentation before performing recovery:
https://developers.cloudflare.com/d1/reference/export-import/

For a live business, maintain at least one independent copy and a tested restore procedure. Cloud provider features are not a substitute for a separate backup.

## Pre-launch acceptance checklist

- [ ] Apply D1 migration successfully
- [ ] Create owner with bootstrap secret; verify second setup attempt is rejected
- [ ] Verify login, logout, session expiry and inactive-user denial
- [ ] Create customer and repair; verify unique sequential ticket number
- [ ] Test every allowed and disallowed status transition
- [ ] Verify delivery is blocked until quote balance is paid
- [ ] Verify payment idempotency and overpayment protection
- [ ] Test receipts in A4 and thermal printer preview; confirm PDF output
- [ ] Test WhatsApp number formatting for actual customer numbers; verify message preview and staff Send action
- [ ] Verify notification log does not claim delivery/read status
- [ ] Verify 30+ day jobs are flagged and no automatic disposal/fee occurs
- [ ] Test staff role restrictions, account deactivation and password reset
- [ ] Test on multiple phones and computers at the same time
- [ ] Export D1 and restore into a separate test database
- [ ] Review Cloudflare quotas, data residency, privacy, retention and local legal obligations
- [ ] Arrange independent technical/security review before entering sensitive real customer data

## Data migration from the old local V3

The previous V3 database was PostgreSQL. This cloud edition starts with a clean D1 database and does not automatically migrate the old data. If the old installation contains records, export them, map the schema carefully, validate totals and ticket references in a staging database, and only then import. Do not overwrite or abandon the old database until migration reconciliation is complete.


## V3.1 Workshop Instrument UI redesign

See [`DESIGN_SYSTEM.md`](./DESIGN_SYSTEM.md) for the product-specific visual direction, nine-pass design changes, functionality-preservation notes and validation status. The UI redesign retains attribution to Damir Sokolovsky's Unslop methodology under CC BY 4.0.


## LED / Smart TV-only specialization

The product scope is LED and Smart TVs only. The intake service categories, fault quick-tags, repair ticket language, TV component inventory labels, dashboard copy and receipt/customer wording are tailored accordingly. See `DESIGN_SYSTEM.md` for exact scope and preserved-functionality notes. Existing status values and API/database contracts are unchanged.
