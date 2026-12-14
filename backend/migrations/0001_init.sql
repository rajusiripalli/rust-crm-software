-- 0001_init

-- Axum CRM Schema

-- People Who can sign in

CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    email  TEXT  NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'member' CHECK (role IN ('admin', 'member')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


CREATE TABLE leads (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    company TEXT NOT NULL DEFAULT '',
    email TEXT NOT NULL UNIQUE DEFAULT '',
    phone TEXT NOT NULL DEFAULT '',
    source TEXT NOT NULL DEFAULT 'Website' Check (source IN ('Website', 'Referral', 'Social Media', 'Other')),
    stage TEXT NOT NULL DEFAULT 'new' check (stage IN ('new', 'contacted', 'qualified', 'proposal', 'won', 'lost')),
    status TEXT NOT NULL DEFAULT 'Active' check (status IN ('Active', 'Inactive')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- People who buy

CREATE TABLE customers (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    company TEXT NOT NULL DEFAULT '',
    email TEXT NOT NULL UNIQUE DEFAULT '',
    phone TEXT NOT NULL DEFAULT '',
    notes TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- money on the way

CREATE TABLE deals (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    customer_id BIGINT REFERENCES customers(id) ON DELETE SET NULL,
    amount DOUBLE PRECISION NOT NULL DEFAULT 0.0 CHECK (amount >= 0),
    stage TEXT NOT NULL DEFAULT 'new' check (stage IN ('new', 'qualified', 'proposal', 'negotiation', 'lost')),
    expected_close DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- calls, meetings, emails, and tasks

CREATE TABLE activities (
    id BIGSERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    related_to TEXT NOT NULL DEFAULT '',
    activity_type TEXT NOT NULL DEFAULT 'call' check (activity_type IN ('call', 'meeting', 'email', 'task')),
    due_at TIMESTAMPTZ,
    status TEXT NOT NULL DEFAULT 'pending' check (status IN ('pending', 'completed')),
    notes TEXT NOT NULL DEFAULT '',
    created_by BIGINT REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


CREATE TABLE reports (
    id BIGSERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    date_from DATE NOT NULL,
    date_to DATE NOT NULL,
    format TEXT NOT NULL DEFAULT 'PDF' check (format IN ('PDF', 'CSV')),
    created_by BIGINT REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (date_from <= date_to)
);

--we often sort leads by when they were added

CREATE INDEX idx_leads_created_at ON leads(created_at);


-- we often filter  deals by stage
CREATE INDEX idx_deals_stage ON deals(stage);

--we often find a customer's deals
CREATE INDEX idx_deals_customer_deals ON deals(customer_id);


-- we often sort activities by due date time
CREATE INDEX idx_activities_due_at ON activities(due_at);
