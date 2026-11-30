#!/usr/bin/env bash
# A repo on a feature branch holding one technical PRD with numbered sections, given thresholds and Success Metrics.
set -euo pipefail
git init -q -b main
git config user.name "Eval Fixture"
git config user.email "fixture@example.com"
cat > README.md <<'MD'
# ledgerly

Invoicing for small businesses. Product requirements live next to the code.
MD
cat > PRD.md <<'MD'
# PRD: Overdue invoice reminders

Owner: Dana Whitfield (Product) · Status: Approved · 2026-11-20

## 1. Background
Small businesses send their invoices from Ledgerly. 18% of invoices are paid more than 30 days late, and owners chase them by hand.

## 2. Goals and Success Metrics
2.1 Cut the share of invoices paid more than 30 days late from 18% to 10% within two quarters of launch.
2.2 At least 60% of active accounts turn reminders on within the first month.

## 3. Requirements

### 3.1 Reminder schedule
The account owner turns reminders on and picks when they go out: 1, 3 or 7 days after the due date. One schedule per account.

### 3.2 Reminder email
Each reminder email shows the invoice number, the amount due, the due date and a link to pay. It goes to the invoice's billing contact.

### 3.3 Stop when paid
Once a payment is recorded for an invoice, no further reminders go out for it. A payment recorded less than 15 minutes before a scheduled reminder still stops that reminder.

### 3.4 Reminder log
The owner sees the reminders sent in the last 90 days: invoice number, recipient, date sent.

## 4. Out of scope
- SMS reminders
- Custom email templates

## 5. Risks
- Reminder emails may land in spam folders.
MD
git add README.md PRD.md
git commit -q -m "docs: PRD for overdue invoice reminders"
git checkout -q -b feature/reminders
