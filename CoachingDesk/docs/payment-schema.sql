-- Illustrative PostgreSQL schema only. Integrate with the final tenant/auth schema before deployment.
-- Assumes tenants(id uuid) already exists. Not a standalone migration.
CREATE TABLE plans (id uuid PRIMARY KEY, name text NOT NULL, active boolean NOT NULL DEFAULT false);
CREATE TABLE plan_versions (id uuid PRIMARY KEY, plan_id uuid NOT NULL REFERENCES plans(id), version integer NOT NULL, price_minor bigint NOT NULL CHECK(price_minor >= 0), currency char(3) NOT NULL, period_months integer NOT NULL CHECK(period_months > 0), features jsonb NOT NULL DEFAULT '{}', UNIQUE(plan_id,version));
CREATE TABLE centre_applications (id uuid PRIMARY KEY, contact_email text NOT NULL, status text NOT NULL DEFAULT 'pending', tenant_id uuid REFERENCES tenants(id), created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE subscription_checkouts (id uuid PRIMARY KEY, application_id uuid REFERENCES centre_applications(id), tenant_id uuid REFERENCES tenants(id), plan_version_id uuid NOT NULL REFERENCES plan_versions(id), amount_minor bigint NOT NULL CHECK(amount_minor >= 0), currency char(3) NOT NULL, provider_order_id text UNIQUE, status text NOT NULL DEFAULT 'pending', created_at timestamptz NOT NULL DEFAULT now(), CHECK ((application_id IS NULL) <> (tenant_id IS NULL)));
CREATE TABLE platform_payments (id uuid PRIMARY KEY, checkout_id uuid NOT NULL REFERENCES subscription_checkouts(id), provider_payment_id text UNIQUE NOT NULL, amount_minor bigint NOT NULL CHECK(amount_minor >= 0), currency char(3) NOT NULL, status text NOT NULL, verified_at timestamptz, captured_at timestamptz);
CREATE TABLE subscriptions (id uuid PRIMARY KEY, tenant_id uuid NOT NULL REFERENCES tenants(id), plan_version_id uuid NOT NULL REFERENCES plan_versions(id), status text NOT NULL, starts_at timestamptz NOT NULL, ends_at timestamptz NOT NULL, grace_until timestamptz, CHECK(ends_at > starts_at));
CREATE TABLE subscription_periods (id uuid PRIMARY KEY, subscription_id uuid NOT NULL REFERENCES subscriptions(id), payment_id uuid UNIQUE NOT NULL REFERENCES platform_payments(id), starts_at timestamptz NOT NULL, ends_at timestamptz NOT NULL, CHECK(ends_at > starts_at));
CREATE TABLE platform_refunds (id uuid PRIMARY KEY, payment_id uuid NOT NULL REFERENCES platform_payments(id), provider_refund_id text UNIQUE NOT NULL, amount_minor bigint NOT NULL CHECK(amount_minor > 0), status text NOT NULL);
CREATE TABLE provider_events (id uuid PRIMARY KEY, provider text NOT NULL, event_id text NOT NULL, received_at timestamptz NOT NULL DEFAULT now(), processed_at timestamptz, status text NOT NULL, UNIQUE(provider,event_id));
CREATE INDEX ON subscription_checkouts(tenant_id);
CREATE INDEX ON platform_payments(checkout_id);
CREATE INDEX ON subscriptions(tenant_id);
-- Student fee tables belong to the separate tenant-scoped academic/finance schema.
-- No live access policies, payment handlers or migrations are installed by this file.
