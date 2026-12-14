-- 0002_demo_data.sql
-- Demo/seed data for the Axum CRM schema.
-- Run after the corrected 0001_init migration.
-- Safe to re-run: unique email values are used with ON CONFLICT DO NOTHING.

-- BEGIN;

-- -- Users who can sign in
-- INSERT INTO users (name, email, password_hash, role)
-- VALUES
--     ('Alex Morgan', 'alex.admin@example.com', '$2b$12$REPLACE_WITH_A_REAL_BCRYPT_HASH', 'admin'),
--     ('Sam Taylor', 'sam.member@example.com', '$2b$12$REPLACE_WITH_A_REAL_BCRYPT_HASH', 'member'),
--     ('Jordan Lee', 'jordan.member@example.com', '$2b$12$REPLACE_WITH_A_REAL_BCRYPT_HASH', 'member')
-- ON CONFLICT (email) DO NOTHING;

-- Customers
INSERT INTO customers (name, company, email, phone, notes)
VALUES
    ('Priya Sharma', 'Bright Solutions', 'priya@brightsolutions.example', '+91-9876543210', 'Interested in CRM implementation and workflow automation.'),
    ('Rahul Verma', 'Northstar Retail', 'rahul@northstar.example', '+91-9876543211', 'Looking for a customer management platform for multiple stores.'),
    ('Ananya Rao', 'CloudNine Technologies', 'ananya@cloudnine.example', '+91-9876543212', 'Technical decision maker; prefers email communication.'),
    ('Vikram Patel', 'Apex Manufacturing', 'vikram@apexmfg.example', '+91-9876543213', 'Needs sales pipeline visibility and reporting.'),
    ('Meera Nair', 'GreenLeaf Foods', 'meera@greenleaf.example', '+91-9876543214', 'Small business; budget-conscious.')
ON CONFLICT (email) DO NOTHING;

-- Leads
INSERT INTO leads (name, company, email, phone, source, stage, status)
VALUES
    ('Kiran Reddy', 'PixelWorks', 'kiran@pixelworks.example', '+91-9000000001', 'Website', 'new', 'Active'),
    ('Divya Iyer', 'Nova Healthcare', 'divya@novahealth.example', '+91-9000000002', 'Referral', 'contacted', 'Active'),
    ('Arjun Das', 'UrbanNest', 'arjun@urbannest.example', '+91-9000000003', 'Social Media', 'qualified', 'Active'),
    ('Sneha Gupta', 'FinEdge', 'sneha@finedge.example', '+91-9000000004', 'Website', 'proposal', 'Active'),
    ('Manoj Kumar', 'QuickCart', 'manoj@quickcart.example', '+91-9000000005', 'Referral', 'won', 'Active'),
    ('Pooja Menon', 'EduBridge', 'pooja@edubridge.example', '+91-9000000006', 'Other', 'lost', 'Inactive'),
    ('Rohit Singh', 'TravelBee', 'rohit@travelbee.example', '+91-9000000007', 'Social Media', 'new', 'Active'),
    ('Lakshmi Rao', 'CarePoint', 'lakshmi@carepoint.example', '+91-9000000008', 'Website', 'contacted', 'Active'),
    ('Aditya Bose', 'BuildRight', 'aditya@buildright.example', '+91-9000000009', 'Referral', 'qualified', 'Active'),
    ('Nisha Shah', 'StyleHub', 'nisha@stylehub.example', '+91-9000000010', 'Other', 'proposal', 'Active')
ON CONFLICT (email) DO NOTHING;

-- Deals linked to existing customers by email
INSERT INTO deals (name, customer_id, amount, stage, expected_close) VALUES
    ('CRM implementation', (SELECT id FROM customers WHERE email = 'priya@brightsolutions.example'), 125000.00, 'proposal', DATE '2027-01-15'),
    ('Retail sales dashboard', (SELECT id FROM customers WHERE email = 'rahul@northstar.example'), 85000.00, 'qualified', DATE '2027-01-25'),
    ('Cloud support package', (SELECT id FROM customers WHERE email = 'ananya@cloudnine.example'), 210000.00, 'negotiation', DATE '2027-01-10'),
    ('Manufacturing CRM rollout', (SELECT id FROM customers WHERE email = 'vikram@apexmfg.example'), 175000.00, 'new', DATE '2027-02-05'),
    ('Food distribution portal', (SELECT id FROM customers WHERE email = 'meera@greenleaf.example'), 65000.00, 'lost', DATE '2026-12-20');

-- Activities linked to an existing user by email
INSERT INTO activities (title, related_to, activity_type, due_at, status, notes) VALUES
    ('Call Priya about proposal', 'Bright Solutions', 'call', TIMESTAMPTZ '2026-12-05 10:00:00+05:30', 'pending', 'Confirm requirements and budget.'),
    ('Product demo for Northstar', 'Northstar Retail', 'meeting', TIMESTAMPTZ '2026-12-06 14:30:00+05:30', 'pending', 'Prepare retail dashboard demo.'),
    ('Send CloudNine pricing', 'CloudNine Technologies', 'email', TIMESTAMPTZ '2026-12-04 16:00:00+05:30', 'completed', 'Pricing proposal sent.' ),
    ('Follow up with Apex', 'Apex Manufacturing', 'task', TIMESTAMPTZ '2026-12-08 11:00:00+05:30', 'pending', 'Share implementation timeline.'),
    ('Review GreenLeaf opportunity', 'GreenLeaf Foods', 'meeting', TIMESTAMPTZ '2026-12-09 15:00:00+05:30', 'completed', 'Opportunity reviewed with sales team.');
