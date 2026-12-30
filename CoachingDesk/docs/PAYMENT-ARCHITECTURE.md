# Payment architecture — release 1

## Boundaries
Platform subscription revenue belongs to CoachingDesk. Student fee collections belong to each centre and are a separate module. No student payment is counted as platform revenue. Release 1 enables Razorpay only for platform subscriptions; student fee records may be recorded offline, with online collection deferred until a separate settlement and compliance design is approved.

## Subscription flow
1. Public website lists active plans and prices from the server. Centre selects a plan and submits an enquiry/checkout application. Create a pending application, not an active tenant.
2. Backend calculates amount and currency from the stored plan version, creates a Razorpay order and stores its ID against the pending checkout. Never trust a browser amount or plan entitlement.
3. Browser opens checkout using the public key ID and order ID. Secret key and webhook secret are server-side secrets, never in client bundles or logs.
4. Backend verifies the checkout signature using the stored order ID, and confirms payment with Razorpay (captured status, matching order, amount and currency). Independently process authenticated webhooks and reconcile pending payments. A browser success callback alone is not proof of payment.
5. In one transaction, record verified payment and grant the subscription entitlement exactly once. Activation requires super-admin approval of the centre application as well as verified payment. If approval is pending, show paid/pending approval; define refund handling for rejected applications before launch.
6. Renewals extend the existing subscription once, according to the agreed billing period; do not double-extend on retries. Expiry and grace period are enforced by the backend. Start with customer-initiated renewal; recurring mandates require separate approval and implementation.
7. Refunds and disputes are recorded separately; update entitlements according to an explicit policy. Never delete financial history.

## Proposed relational schema (design, not a migration)
- plan_versions(id PK, plan_id FK, version, price_minor bigint >= 0, currency, period_months, features jsonb, published_at); immutable after sale.
- plans(id PK, name, active)
- centre_applications(id PK, contact_email, status, reviewed_by FK, tenant_id nullable FK, created_at)
- subscription_checkouts(id PK, application_id nullable FK, tenant_id nullable FK, plan_version_id FK, amount_minor bigint, currency, provider_order_id unique, status, created_at); exactly one of application_id or tenant_id.
- platform_payments(id PK, checkout_id FK, provider_payment_id unique, amount_minor, currency, status, verified_at, captured_at)
- subscriptions(id PK, tenant_id FK, plan_version_id FK, status, starts_at, ends_at, grace_until)
- subscription_periods(id PK, subscription_id FK, payment_id unique FK, starts_at, ends_at)
- platform_refunds(id PK, payment_id FK, provider_refund_id unique, amount_minor, status)
- provider_events(id PK, provider, event_id, received_at, processed_at, status, unique(provider,event_id)); retain minimal necessary event data.
- audit_logs(id PK, actor_id, tenant_id nullable, action, entity_id, created_at)
- student_fee_invoices(id PK, tenant_id FK, student_id FK, amount_minor, currency, due_at)
- student_fee_payments(id PK, tenant_id FK, invoice_id FK, amount_minor, method, recorded_by FK, recorded_at)
- student_fee_refunds(id PK, tenant_id FK, payment_id FK, amount_minor, recorded_at)
Use tenant-scoped composite foreign keys for student fee records and students. Restrict platform payment records to authorised platform operators; expose only a centre's own subscription status and receipts to its admin. Keep provider order/payment IDs and unique event IDs indexed. Use integer minor units, UTC timestamps, transactional updates and reconciliation jobs.

## Super Admin
Manage plans and versions, view payments and verification status, approve applications, review renewals and refunds, and audit changes. Integration credentials belong in server secret management, not ordinary editable client settings. Plan changes do not retroactively change paid terms.

## Pending decisions
Pricing, billing period, trial, grace period, approval/rejection refund policy, tax/invoicing, recurring mandates, hosting and Razorpay account setup remain unconfirmed. No live payment processing is enabled in this preview.
