-- DronaHQ MCP Showcase: PostgreSQL demo database
-- Purpose: deterministic, resettable sample data for the 10 app concepts
-- in the DronaHQ MCP Ops App Prompt Pack.
--
-- Run with: psql "$DATABASE_URL" -f dronahq_mcp_demo_seed.sql
-- Compatible with PostgreSQL 13+ (also suitable for Neon, Supabase, and local PostgreSQL).
--
-- Safety: this script drops ONLY the dedicated dronahq_demo schema, then recreates it.
-- Change the schema name below if you need to preserve an existing dronahq_demo schema.

DROP SCHEMA IF EXISTS dronahq_demo CASCADE;
CREATE SCHEMA dronahq_demo;
SET search_path TO dronahq_demo, public;

-- ---------------------------------------------------------------------------
-- 1. CRM & SALES OPERATIONS
-- ---------------------------------------------------------------------------

CREATE TABLE accounts (
    account_id       SERIAL PRIMARY KEY,
    account_name     TEXT NOT NULL,
    industry         TEXT NOT NULL,
    website          TEXT,
    city             TEXT,
    account_owner    TEXT NOT NULL,
    health_status    TEXT NOT NULL CHECK (health_status IN ('Healthy','At Risk','Critical')),
    annual_revenue   NUMERIC(14,2),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE contacts (
    contact_id       SERIAL PRIMARY KEY,
    account_id       INT NOT NULL REFERENCES accounts(account_id),
    first_name       TEXT NOT NULL,
    last_name        TEXT NOT NULL,
    email            TEXT UNIQUE NOT NULL,
    job_title        TEXT,
    phone            TEXT,
    is_primary       BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE opportunities (
    opportunity_id   SERIAL PRIMARY KEY,
    account_id       INT NOT NULL REFERENCES accounts(account_id),
    opportunity_name TEXT NOT NULL,
    deal_value       NUMERIC(14,2) NOT NULL CHECK (deal_value > 0),
    stage            TEXT NOT NULL CHECK (stage IN ('Lead','Qualified','Proposal','Negotiation','Closed Won','Closed Lost')),
    probability      INT NOT NULL CHECK (probability BETWEEN 0 AND 100),
    sales_owner      TEXT NOT NULL,
    expected_close_date DATE NOT NULL,
    last_activity_at TIMESTAMPTZ NOT NULL,
    next_action      TEXT
);

CREATE TABLE crm_activities (
    activity_id      SERIAL PRIMARY KEY,
    account_id       INT NOT NULL REFERENCES accounts(account_id),
    opportunity_id   INT REFERENCES opportunities(opportunity_id),
    activity_type    TEXT NOT NULL,
    subject          TEXT NOT NULL,
    activity_date    TIMESTAMPTZ NOT NULL,
    notes            TEXT
);

INSERT INTO accounts (account_name,industry,website,city,account_owner,health_status,annual_revenue) VALUES
('Northstar Retail','Retail','https://northstar.example','Mumbai','Aarav Mehta','Healthy',12500000),
('BrightPath Finance','Financial Services','https://brightpath.example','Bengaluru','Maya Iyer','At Risk',8400000),
('UrbanNest Living','E-commerce','https://urbannest.example','Pune','Rohan Shah','Critical',5200000),
('Vertex Manufacturing','Manufacturing','https://vertex.example','Chennai','Aarav Mehta','Healthy',19600000),
('CloudHarbor Systems','Software','https://cloudharbor.example','Hyderabad','Maya Iyer','At Risk',11100000);

INSERT INTO contacts (account_id,first_name,last_name,email,job_title,phone,is_primary) VALUES
(1,'Priya','Nair','priya.nair@northstar.example','VP Operations','+91-90000-10001',TRUE),
(1,'Kabir','Sethi','kabir.sethi@northstar.example','Head of Technology','+91-90000-10002',FALSE),
(2,'Ananya','Rao','ananya.rao@brightpath.example','CTO','+91-90000-10003',TRUE),
(3,'Dev','Kapoor','dev.kapoor@urbannest.example','COO','+91-90000-10004',TRUE),
(4,'Ishita','Menon','ishita.menon@vertex.example','IT Director','+91-90000-10005',TRUE),
(5,'Neel','Desai','neel.desai@cloudharbor.example','VP Engineering','+91-90000-10006',TRUE);

INSERT INTO opportunities (account_id,opportunity_name,deal_value,stage,probability,sales_owner,expected_close_date,last_activity_at,next_action) VALUES
(1,'Store Operations Console',48000,'Negotiation',75,'Aarav Mehta',CURRENT_DATE + 18, NOW() - INTERVAL '2 days','Share revised rollout plan'),
(2,'Loan Operations Workflow',72000,'Proposal',55,'Maya Iyer',CURRENT_DATE + 25, NOW() - INTERVAL '18 days','Schedule technical validation'),
(3,'Returns Management App',26000,'Qualified',35,'Rohan Shah',CURRENT_DATE + 35, NOW() - INTERVAL '16 days','Confirm integration requirements'),
(4,'Plant Maintenance Portal',91000,'Closed Won',100,'Aarav Mehta',CURRENT_DATE - 8, NOW() - INTERVAL '1 day','Plan implementation kickoff'),
(5,'Internal Admin Platform',54000,'Proposal',60,'Maya Iyer',CURRENT_DATE + 42, NOW() - INTERVAL '4 days','Review security questionnaire');

INSERT INTO crm_activities (account_id,opportunity_id,activity_type,subject,activity_date,notes) VALUES
(1,1,'Meeting','Operations discovery',NOW() - INTERVAL '2 days','Reviewed store-level workflows and rollout scope'),
(2,2,'Email','Technical follow-up',NOW() - INTERVAL '18 days','Waiting for database and SSO requirements'),
(3,3,'Call','Returns process discussion',NOW() - INTERVAL '16 days','Customer requested a revised process map'),
(4,4,'Meeting','Commercial approval',NOW() - INTERVAL '1 day','Statement of work approved'),
(5,5,'Demo','Admin platform walkthrough',NOW() - INTERVAL '4 days','Engineering team requested deployment details');

-- ---------------------------------------------------------------------------
-- 2. EMPLOYEE ONBOARDING & IT ASSETS
-- ---------------------------------------------------------------------------

CREATE TABLE employees (
    employee_id      SERIAL PRIMARY KEY,
    employee_code    TEXT UNIQUE NOT NULL,
    first_name       TEXT NOT NULL,
    last_name        TEXT NOT NULL,
    work_email       TEXT UNIQUE NOT NULL,
    department       TEXT NOT NULL,
    job_title        TEXT NOT NULL,
    manager_name     TEXT,
    location         TEXT,
    hire_date        DATE NOT NULL,
    employment_status TEXT NOT NULL CHECK (employment_status IN ('Onboarding','Active','On Leave','Exited'))
);

CREATE TABLE it_assets (
    asset_id         SERIAL PRIMARY KEY,
    asset_tag        TEXT UNIQUE NOT NULL,
    asset_type       TEXT NOT NULL,
    brand_model      TEXT NOT NULL,
    serial_number    TEXT UNIQUE NOT NULL,
    purchase_value   NUMERIC(12,2) NOT NULL,
    asset_status     TEXT NOT NULL CHECK (asset_status IN ('Available','Assigned','In Repair','Retired')),
    location         TEXT
);

CREATE TABLE asset_allocations (
    allocation_id    SERIAL PRIMARY KEY,
    asset_id         INT NOT NULL REFERENCES it_assets(asset_id),
    employee_id      INT NOT NULL REFERENCES employees(employee_id),
    assigned_date    DATE NOT NULL,
    due_return_date  DATE,
    returned_date    DATE,
    allocation_status TEXT NOT NULL CHECK (allocation_status IN ('Assigned','Returned','Overdue'))
);

CREATE TABLE onboarding_tasks (
    task_id          SERIAL PRIMARY KEY,
    employee_id      INT NOT NULL REFERENCES employees(employee_id),
    task_name        TEXT NOT NULL,
    owner_name       TEXT NOT NULL,
    due_date         DATE NOT NULL,
    task_status      TEXT NOT NULL CHECK (task_status IN ('Not Started','In Progress','Completed','Blocked'))
);

INSERT INTO employees (employee_code,first_name,last_name,work_email,department,job_title,manager_name,location,hire_date,employment_status) VALUES
('EMP-1001','Aditi','Kulkarni','aditi.kulkarni@demo.example','Engineering','Backend Engineer','Sameer Joshi','Pune',CURRENT_DATE - 12,'Onboarding'),
('EMP-1002','Rahul','Verma','rahul.verma@demo.example','Operations','Operations Analyst','Priya Nair','Mumbai',CURRENT_DATE - 400,'Active'),
('EMP-1003','Meera','Thomas','meera.thomas@demo.example','Finance','Finance Associate','Karan Bhat','Bengaluru',CURRENT_DATE - 7,'Onboarding'),
('EMP-1004','Arjun','Patel','arjun.patel@demo.example','IT','IT Administrator','Sameer Joshi','Hyderabad',CURRENT_DATE - 800,'Active'),
('EMP-1005','Sana','Khan','sana.khan@demo.example','Customer Success','Support Specialist','Nisha Roy','Chennai',CURRENT_DATE - 250,'On Leave');

INSERT INTO it_assets (asset_tag,asset_type,brand_model,serial_number,purchase_value,asset_status,location) VALUES
('AST-LAP-001','Laptop','Dell Latitude 5450','SN-DELL-54001',98000,'Assigned','Pune'),
('AST-LAP-002','Laptop','MacBook Pro 14','SN-APL-14002',185000,'Available','Mumbai'),
('AST-MON-003','Monitor','LG 27UP850','SN-LG-27003',32000,'Assigned','Bengaluru'),
('AST-PHN-004','Mobile','Samsung Galaxy S24','SN-SAM-24004',76000,'In Repair','Hyderabad'),
('AST-LAP-005','Laptop','Lenovo ThinkPad T14','SN-LEN-14005',112000,'Assigned','Chennai');

INSERT INTO asset_allocations (asset_id,employee_id,assigned_date,due_return_date,returned_date,allocation_status) VALUES
(1,1,CURRENT_DATE - 10,CURRENT_DATE + 355,NULL,'Assigned'),
(3,2,CURRENT_DATE - 300,CURRENT_DATE + 65,NULL,'Assigned'),
(4,4,CURRENT_DATE - 200,CURRENT_DATE - 10,NULL,'Overdue'),
(5,5,CURRENT_DATE - 180,CURRENT_DATE + 185,NULL,'Assigned');

INSERT INTO onboarding_tasks (employee_id,task_name,owner_name,due_date,task_status) VALUES
(1,'Complete HR documentation','People Ops',CURRENT_DATE - 5,'Completed'),
(1,'Provision engineering access','IT Helpdesk',CURRENT_DATE + 1,'In Progress'),
(1,'Assign laptop and peripherals','IT Helpdesk',CURRENT_DATE + 2,'Not Started'),
(1,'Manager orientation','Sameer Joshi',CURRENT_DATE + 4,'Not Started'),
(3,'Verify bank and tax details','People Ops',CURRENT_DATE + 1,'Blocked'),
(3,'Provision finance applications','IT Helpdesk',CURRENT_DATE + 3,'Not Started');

-- ---------------------------------------------------------------------------
-- 3. CUSTOMER SUCCESS & SUPPORT TICKETS
-- ---------------------------------------------------------------------------

CREATE TABLE support_tickets (
    ticket_id        SERIAL PRIMARY KEY,
    ticket_number    TEXT UNIQUE NOT NULL,
    account_id       INT REFERENCES accounts(account_id),
    customer_name    TEXT NOT NULL,
    subject          TEXT NOT NULL,
    description      TEXT,
    category         TEXT NOT NULL,
    priority         TEXT NOT NULL CHECK (priority IN ('Low','Medium','High','Critical')),
    ticket_status    TEXT NOT NULL CHECK (ticket_status IN ('Open','In Progress','Waiting on Customer','Resolved','Closed')),
    assigned_to      TEXT NOT NULL,
    created_at       TIMESTAMPTZ NOT NULL,
    updated_at       TIMESTAMPTZ NOT NULL,
    due_at           TIMESTAMPTZ,
    resolution_notes TEXT
);

CREATE TABLE customer_subscriptions (
    subscription_id  SERIAL PRIMARY KEY,
    account_id       INT NOT NULL REFERENCES accounts(account_id),
    plan_name        TEXT NOT NULL,
    monthly_value    NUMERIC(12,2) NOT NULL,
    start_date       DATE NOT NULL,
    renewal_date     DATE NOT NULL,
    subscription_status TEXT NOT NULL CHECK (subscription_status IN ('Active','Trial','Past Due','Cancelled'))
);

CREATE TABLE customer_interactions (
    interaction_id   SERIAL PRIMARY KEY,
    account_id       INT NOT NULL REFERENCES accounts(account_id),
    interaction_type TEXT NOT NULL,
    interaction_date TIMESTAMPTZ NOT NULL,
    owner_name       TEXT NOT NULL,
    summary          TEXT NOT NULL
);

INSERT INTO support_tickets (ticket_number,account_id,customer_name,subject,description,category,priority,ticket_status,assigned_to,created_at,updated_at,due_at,resolution_notes) VALUES
('TKT-2401',2,'BrightPath Finance','SSO login intermittently fails','Some users receive an authentication error after session refresh.','Authentication','Critical','In Progress','Nisha Roy',NOW() - INTERVAL '2 days',NOW() - INTERVAL '1 hour',NOW() + INTERVAL '4 hours',NULL),
('TKT-2402',3,'UrbanNest Living','Order sync is delayed','Recent order updates are taking longer than expected to appear.','Integration','High','Open','Sana Khan',NOW() - INTERVAL '1 day',NOW() - INTERVAL '20 hours',NOW() + INTERVAL '8 hours',NULL),
('TKT-2403',1,'Northstar Retail','Add a user to the operations workspace','A new regional manager needs access to the store dashboard.','Access Request','Low','Waiting on Customer','Rahul Verma',NOW() - INTERVAL '3 days',NOW() - INTERVAL '1 day',NOW() + INTERVAL '2 days',NULL),
('TKT-2404',5,'CloudHarbor Systems','API response timeout','A report screen times out when loading a large date range.','Performance','High','In Progress','Nisha Roy',NOW() - INTERVAL '5 days',NOW() - INTERVAL '3 hours',NOW() + INTERVAL '1 day',NULL),
('TKT-2405',4,'Vertex Manufacturing','Inspection form layout issue','The remarks field is clipped on smaller mobile screens.','Product Support','Medium','Resolved','Sana Khan',NOW() - INTERVAL '6 days',NOW() - INTERVAL '2 days',NOW() - INTERVAL '1 day','Updated responsive field layout and verified on mobile.');

INSERT INTO customer_subscriptions (account_id,plan_name,monthly_value,start_date,renewal_date,subscription_status) VALUES
(1,'Business',1800,CURRENT_DATE - 300,CURRENT_DATE + 65,'Active'),
(2,'Enterprise',4200,CURRENT_DATE - 340,CURRENT_DATE + 22,'Active'),
(3,'Growth',950,CURRENT_DATE - 180,CURRENT_DATE + 14,'Active'),
(4,'Enterprise',5100,CURRENT_DATE - 500,CURRENT_DATE + 120,'Active'),
(5,'Business',2200,CURRENT_DATE - 250,CURRENT_DATE + 28,'Past Due');

INSERT INTO customer_interactions (account_id,interaction_type,interaction_date,owner_name,summary) VALUES
(1,'Quarterly Business Review',NOW() - INTERVAL '10 days','Aarav Mehta','Reviewed adoption and upcoming store rollout'),
(2,'Escalation Call',NOW() - INTERVAL '1 day','Maya Iyer','Agreed on SSO troubleshooting and executive update'),
(3,'Support Follow-up',NOW() - INTERVAL '3 days','Rohan Shah','Discussed order sync issue and expected resolution'),
(4,'Training',NOW() - INTERVAL '12 days','Aarav Mehta','Completed supervisor training for inspection workflows'),
(5,'Renewal Discussion',NOW() - INTERVAL '6 days','Maya Iyer','Reviewed renewal options and outstanding invoice');

-- ---------------------------------------------------------------------------
-- 4. PROJECT DELIVERY & RESOURCE MANAGEMENT
-- ---------------------------------------------------------------------------

CREATE TABLE projects (
    project_id       SERIAL PRIMARY KEY,
    project_code     TEXT UNIQUE NOT NULL,
    project_name     TEXT NOT NULL,
    client_name      TEXT NOT NULL,
    project_owner    TEXT NOT NULL,
    department       TEXT NOT NULL,
    start_date       DATE NOT NULL,
    due_date         DATE NOT NULL,
    project_status   TEXT NOT NULL CHECK (project_status IN ('Planning','Active','At Risk','Delayed','Completed')),
    budget            NUMERIC(14,2) NOT NULL
);

CREATE TABLE project_tasks (
    project_task_id  SERIAL PRIMARY KEY,
    project_id       INT NOT NULL REFERENCES projects(project_id),
    task_name        TEXT NOT NULL,
    assignee         TEXT NOT NULL,
    estimated_hours  NUMERIC(7,2) NOT NULL,
    actual_hours     NUMERIC(7,2) NOT NULL DEFAULT 0,
    task_status      TEXT NOT NULL CHECK (task_status IN ('To Do','In Progress','Blocked','Done')),
    due_date         DATE NOT NULL,
    completed_at     TIMESTAMPTZ
);

CREATE TABLE resource_capacity (
    resource_id      SERIAL PRIMARY KEY,
    employee_name    TEXT NOT NULL,
    team_name        TEXT NOT NULL,
    weekly_capacity_hours NUMERIC(5,2) NOT NULL,
    allocated_hours  NUMERIC(5,2) NOT NULL,
    week_start       DATE NOT NULL
);

INSERT INTO projects (project_code,project_name,client_name,project_owner,department,start_date,due_date,project_status,budget) VALUES
('PRJ-501','Customer Portal Refresh','Northstar Retail','Ira Sen','Engineering',CURRENT_DATE - 35,CURRENT_DATE + 12,'At Risk',180000),
('PRJ-502','Loan Workflow Automation','BrightPath Finance','Sameer Joshi','Engineering',CURRENT_DATE - 20,CURRENT_DATE + 30,'Active',260000),
('PRJ-503','Warehouse Visibility','Vertex Manufacturing','Kavya Rao','Operations',CURRENT_DATE - 60,CURRENT_DATE - 5,'Delayed',145000),
('PRJ-504','Support Analytics','CloudHarbor Systems','Ira Sen','Data',CURRENT_DATE - 10,CURRENT_DATE + 45,'Planning',95000);

INSERT INTO project_tasks (project_id,task_name,assignee,estimated_hours,actual_hours,task_status,due_date,completed_at) VALUES
(1,'Design customer overview','Ira Sen',18,20,'Done',CURRENT_DATE - 20,NOW() - INTERVAL '15 days'),
(1,'Implement account timeline','Dev Malhotra',32,27,'In Progress',CURRENT_DATE + 2,NULL),
(1,'UAT and sign-off','Nisha Roy',16,0,'Blocked',CURRENT_DATE + 8,NULL),
(2,'Map approval rules','Sameer Joshi',20,18,'Done',CURRENT_DATE - 4,NOW() - INTERVAL '3 days'),
(2,'Build loan review screen','Dev Malhotra',40,22,'In Progress',CURRENT_DATE + 12,NULL),
(3,'Warehouse stock import','Kavya Rao',24,30,'Blocked',CURRENT_DATE - 12,NULL),
(3,'Movement history report','Ira Sen',20,12,'In Progress',CURRENT_DATE - 3,NULL),
(4,'Define support KPIs','Nisha Roy',12,0,'To Do',CURRENT_DATE + 20,NULL);

INSERT INTO resource_capacity (employee_name,team_name,weekly_capacity_hours,allocated_hours,week_start) VALUES
('Ira Sen','Engineering',40,46,date_trunc('week',CURRENT_DATE)::date),
('Dev Malhotra','Engineering',40,52,date_trunc('week',CURRENT_DATE)::date),
('Nisha Roy','Customer Success',40,34,date_trunc('week',CURRENT_DATE)::date),
('Sameer Joshi','Engineering',40,38,date_trunc('week',CURRENT_DATE)::date),
('Kavya Rao','Operations',40,44,date_trunc('week',CURRENT_DATE)::date);

-- ---------------------------------------------------------------------------
-- 5. PROCUREMENT & VENDOR MANAGEMENT
-- ---------------------------------------------------------------------------

CREATE TABLE vendors (
    vendor_id        SERIAL PRIMARY KEY,
    vendor_code      TEXT UNIQUE NOT NULL,
    vendor_name      TEXT NOT NULL,
    category         TEXT NOT NULL,
    contact_name     TEXT NOT NULL,
    email            TEXT NOT NULL,
    phone            TEXT,
    city             TEXT,
    compliance_status TEXT NOT NULL CHECK (compliance_status IN ('Approved','Pending Review','Expired','Rejected')),
    performance_rating NUMERIC(2,1) CHECK (performance_rating BETWEEN 0 AND 5)
);

CREATE TABLE purchase_requisitions (
    requisition_id   SERIAL PRIMARY KEY,
    request_number   TEXT UNIQUE NOT NULL,
    requester_name   TEXT NOT NULL,
    department       TEXT NOT NULL,
    item_description TEXT NOT NULL,
    quantity         INT NOT NULL CHECK (quantity > 0),
    estimated_total  NUMERIC(14,2) NOT NULL CHECK (estimated_total > 0),
    preferred_vendor_id INT REFERENCES vendors(vendor_id),
    business_justification TEXT,
    request_status   TEXT NOT NULL CHECK (request_status IN ('Draft','Pending Manager','Pending Finance','Pending Department Head','Approved','Rejected','Ordered')),
    submitted_at     TIMESTAMPTZ NOT NULL
);

CREATE TABLE purchase_orders (
    purchase_order_id SERIAL PRIMARY KEY,
    po_number        TEXT UNIQUE NOT NULL,
    vendor_id        INT NOT NULL REFERENCES vendors(vendor_id),
    requisition_id   INT REFERENCES purchase_requisitions(requisition_id),
    order_date       DATE NOT NULL,
    expected_delivery DATE NOT NULL,
    po_status        TEXT NOT NULL CHECK (po_status IN ('Draft','Sent','Partially Received','Received','Cancelled')),
    total_amount     NUMERIC(14,2) NOT NULL
);

CREATE TABLE vendor_quotes (
    quote_id         SERIAL PRIMARY KEY,
    requisition_id   INT NOT NULL REFERENCES purchase_requisitions(requisition_id),
    vendor_id        INT NOT NULL REFERENCES vendors(vendor_id),
    quoted_amount    NUMERIC(14,2) NOT NULL,
    lead_time_days   INT NOT NULL,
    quote_valid_until DATE NOT NULL,
    quote_status     TEXT NOT NULL CHECK (quote_status IN ('Received','Selected','Declined','Expired'))
);

CREATE TABLE approval_history (
    approval_id      SERIAL PRIMARY KEY,
    requisition_id   INT NOT NULL REFERENCES purchase_requisitions(requisition_id),
    approver_name    TEXT NOT NULL,
    approval_role    TEXT NOT NULL,
    decision         TEXT NOT NULL CHECK (decision IN ('Approved','Rejected','Pending')),
    decision_at      TIMESTAMPTZ,
    comments         TEXT
);

INSERT INTO vendors (vendor_code,vendor_name,category,contact_name,email,phone,city,compliance_status,performance_rating) VALUES
('VEN-001','Apex Office Systems','IT Hardware','Ritika Bose','ritika@apex.example','+91-80000-20001','Mumbai','Approved',4.6),
('VEN-002','CloudNine Software','Software Licenses','Manav Arora','manav@cloudnine.example','+91-80000-20002','Bengaluru','Approved',4.8),
('VEN-003','Metro Industrial Supply','Industrial Equipment','Pooja Pillai','pooja@metroindustrial.example','+91-80000-20003','Chennai','Pending Review',4.1),
('VEN-004','GreenRoute Logistics','Logistics','Adil Khan','adil@greenroute.example','+91-80000-20004','Pune','Expired',3.7),
('VEN-005','SecureStack Services','Security Services','Tara Menon','tara@securestack.example','+91-80000-20005','Hyderabad','Approved',4.4);

INSERT INTO purchase_requisitions (request_number,requester_name,department,item_description,quantity,estimated_total,preferred_vendor_id,business_justification,request_status,submitted_at) VALUES
('PR-9001','Arjun Patel','IT','Developer laptops',4,420000,1,'Replace ageing engineering devices','Pending Department Head',NOW() - INTERVAL '2 days'),
('PR-9002','Meera Thomas','Finance','Expense management licenses',25,78000,2,'Standardize employee expense submissions','Pending Finance',NOW() - INTERVAL '1 day'),
('PR-9003','Kavya Rao','Operations','Barcode scanners',8,64000,3,'Improve warehouse receiving accuracy','Pending Manager',NOW() - INTERVAL '4 hours'),
('PR-9004','Rahul Verma','Operations','Packing station supplies',30,18500,4,'Support seasonal order volume','Approved',NOW() - INTERVAL '5 days'),
('PR-9005','Sameer Joshi','IT','Security assessment',1,92000,5,'Annual application security review','Pending Finance',NOW() - INTERVAL '3 days');

INSERT INTO purchase_orders (po_number,vendor_id,requisition_id,order_date,expected_delivery,po_status,total_amount) VALUES
('PO-7001',1,1,CURRENT_DATE - 1,CURRENT_DATE + 8,'Sent',420000),
('PO-7002',2,2,CURRENT_DATE - 4,CURRENT_DATE + 2,'Partially Received',78000),
('PO-7003',4,4,CURRENT_DATE - 3,CURRENT_DATE + 1,'Received',18500);

INSERT INTO vendor_quotes (requisition_id,vendor_id,quoted_amount,lead_time_days,quote_valid_until,quote_status) VALUES
(1,1,420000,8,CURRENT_DATE + 14,'Selected'),
(1,3,438000,12,CURRENT_DATE + 10,'Received'),
(2,2,78000,5,CURRENT_DATE + 7,'Selected'),
(3,3,64000,10,CURRENT_DATE + 9,'Received'),
(3,1,69500,6,CURRENT_DATE + 5,'Received');

INSERT INTO approval_history (requisition_id,approver_name,approval_role,decision,decision_at,comments) VALUES
(1,'Priya Nair','Manager','Approved',NOW() - INTERVAL '1 day','Business need confirmed'),
(1,'Karan Bhat','Finance','Approved',NOW() - INTERVAL '12 hours','Budget available'),
(1,'Ishita Menon','Department Head','Pending',NULL,'Awaiting final approval'),
(2,'Rahul Verma','Manager','Approved',NOW() - INTERVAL '18 hours','Approved for finance team'),
(2,'Karan Bhat','Finance','Pending',NULL,'Reviewing annual license cost'),
(3,'Priya Nair','Manager','Pending',NULL,'Awaiting manager review');

-- ---------------------------------------------------------------------------
-- 6. INVENTORY & WAREHOUSE OPERATIONS
-- ---------------------------------------------------------------------------

CREATE TABLE warehouses (
    warehouse_id     SERIAL PRIMARY KEY,
    warehouse_code   TEXT UNIQUE NOT NULL,
    warehouse_name   TEXT NOT NULL,
    city             TEXT NOT NULL,
    warehouse_manager TEXT NOT NULL
);

CREATE TABLE products (
    product_id       SERIAL PRIMARY KEY,
    sku              TEXT UNIQUE NOT NULL,
    product_name     TEXT NOT NULL,
    category         TEXT NOT NULL,
    unit_of_measure  TEXT NOT NULL DEFAULT 'unit',
    unit_cost        NUMERIC(12,2) NOT NULL,
    reorder_threshold INT NOT NULL,
    barcode          TEXT UNIQUE
);

CREATE TABLE inventory_stock (
    stock_id         SERIAL PRIMARY KEY,
    product_id       INT NOT NULL REFERENCES products(product_id),
    warehouse_id     INT NOT NULL REFERENCES warehouses(warehouse_id),
    quantity_on_hand INT NOT NULL CHECK (quantity_on_hand >= 0),
    quantity_reserved INT NOT NULL DEFAULT 0 CHECK (quantity_reserved >= 0),
    bin_location     TEXT NOT NULL,
    last_counted_at  TIMESTAMPTZ NOT NULL,
    UNIQUE(product_id,warehouse_id)
);

CREATE TABLE stock_movements (
    movement_id      SERIAL PRIMARY KEY,
    product_id       INT NOT NULL REFERENCES products(product_id),
    warehouse_id     INT NOT NULL REFERENCES warehouses(warehouse_id),
    movement_type    TEXT NOT NULL CHECK (movement_type IN ('Goods Received','Order Fulfilled','Transfer In','Transfer Out','Adjustment')),
    quantity         INT NOT NULL,
    reference_number TEXT,
    movement_at      TIMESTAMPTZ NOT NULL,
    notes            TEXT
);

INSERT INTO warehouses (warehouse_code,warehouse_name,city,warehouse_manager) VALUES
('WH-MUM','Mumbai Central Warehouse','Mumbai','Rahul Verma'),
('WH-BLR','Bengaluru Distribution Hub','Bengaluru','Kavya Rao'),
('WH-PUN','Pune Fulfilment Centre','Pune','Adil Khan');

INSERT INTO products (sku,product_name,category,unit_of_measure,unit_cost,reorder_threshold,barcode) VALUES
('SKU-LAP-14','Business Laptop 14-inch','Electronics','unit',68000,10,'8901000000011'),
('SKU-MON-27','27-inch Monitor','Electronics','unit',14500,15,'8901000000028'),
('SKU-DOCK-01','USB-C Docking Station','Accessories','unit',8200,20,'8901000000035'),
('SKU-CHR-ERG','Ergonomic Office Chair','Furniture','unit',12500,12,'8901000000042'),
('SKU-SCN-02','Handheld Barcode Scanner','Warehouse Equipment','unit',7600,8,'8901000000059'),
('SKU-KEY-01','Wireless Keyboard','Accessories','unit',1800,25,'8901000000066');

INSERT INTO inventory_stock (product_id,warehouse_id,quantity_on_hand,quantity_reserved,bin_location,last_counted_at) VALUES
(1,1,18,5,'A-01-01',NOW() - INTERVAL '1 day'),
(1,2,7,2,'A-02-03',NOW() - INTERVAL '2 days'),
(2,1,32,4,'B-01-02',NOW() - INTERVAL '1 day'),
(2,3,9,1,'B-03-01',NOW() - INTERVAL '3 days'),
(3,1,12,3,'C-02-04',NOW() - INTERVAL '1 day'),
(3,2,28,6,'C-01-02',NOW() - INTERVAL '2 days'),
(4,2,6,1,'D-01-01',NOW() - INTERVAL '2 days'),
(5,3,4,0,'E-02-02',NOW() - INTERVAL '1 day'),
(6,1,45,8,'F-01-04',NOW() - INTERVAL '1 day'),
(6,2,22,2,'F-02-01',NOW() - INTERVAL '2 days');

INSERT INTO stock_movements (product_id,warehouse_id,movement_type,quantity,reference_number,movement_at,notes) VALUES
(1,1,'Goods Received',10,'GRN-1001',NOW() - INTERVAL '10 days','Quarterly laptop replenishment'),
(1,1,'Order Fulfilled',-3,'SO-5001',NOW() - INTERVAL '4 days','Fulfilled internal device request'),
(2,3,'Goods Received',12,'GRN-1002',NOW() - INTERVAL '8 days','Monitor replenishment'),
(3,1,'Order Fulfilled',-5,'SO-5002',NOW() - INTERVAL '2 days','Docking stations issued to IT'),
(5,3,'Adjustment',-2,'ADJ-2001',NOW() - INTERVAL '1 day','Damaged units removed after count'),
(6,2,'Transfer In',10,'TRF-3001',NOW() - INTERVAL '3 days','Transfer from Mumbai warehouse');

-- ---------------------------------------------------------------------------
-- 7. FINANCE & EXPENSE APPROVALS
-- ---------------------------------------------------------------------------

CREATE TABLE department_budgets (
    budget_id        SERIAL PRIMARY KEY,
    department       TEXT NOT NULL,
    fiscal_year      INT NOT NULL,
    budget_amount    NUMERIC(14,2) NOT NULL,
    spent_amount     NUMERIC(14,2) NOT NULL DEFAULT 0,
    UNIQUE(department,fiscal_year)
);

CREATE TABLE expenses (
    expense_id       SERIAL PRIMARY KEY,
    expense_number   TEXT UNIQUE NOT NULL,
    employee_id      INT NOT NULL REFERENCES employees(employee_id),
    department       TEXT NOT NULL,
    expense_category TEXT NOT NULL,
    amount           NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    transaction_date DATE NOT NULL,
    business_justification TEXT NOT NULL,
    receipt_reference TEXT,
    expense_status   TEXT NOT NULL CHECK (expense_status IN ('Draft','Pending Manager','Pending Finance','Approved','Rejected','Reimbursed')),
    submitted_at     TIMESTAMPTZ NOT NULL
);

CREATE TABLE expense_approvals (
    expense_approval_id SERIAL PRIMARY KEY,
    expense_id       INT NOT NULL REFERENCES expenses(expense_id),
    approver_name    TEXT NOT NULL,
    approver_role    TEXT NOT NULL,
    decision         TEXT NOT NULL CHECK (decision IN ('Approved','Rejected','Pending','More Information')),
    decision_at      TIMESTAMPTZ,
    comments         TEXT
);

INSERT INTO department_budgets (department,fiscal_year,budget_amount,spent_amount) VALUES
('Engineering',2026,1800000,1125000),
('Operations',2026,950000,720000),
('Finance',2026,600000,255000),
('IT',2026,850000,610000),
('Customer Success',2026,700000,480000);

INSERT INTO expenses (expense_number,employee_id,department,expense_category,amount,transaction_date,business_justification,receipt_reference,expense_status,submitted_at) VALUES
('EXP-3101',2,'Operations','Travel',8450,CURRENT_DATE - 4,'Visit to Mumbai fulfilment centre','receipt-exp-3101.pdf','Pending Manager',NOW() - INTERVAL '2 days'),
('EXP-3102',3,'Finance','Software',12999,CURRENT_DATE - 8,'Monthly finance reporting tool','receipt-exp-3102.pdf','Pending Finance',NOW() - INTERVAL '6 days'),
('EXP-3103',4,'IT','Hardware',26500,CURRENT_DATE - 3,'Replacement network equipment','receipt-exp-3103.pdf','Approved',NOW() - INTERVAL '2 days'),
('EXP-3104',5,'Customer Success','Meals',1850,CURRENT_DATE - 2,'Customer escalation meeting','receipt-exp-3104.pdf','Rejected',NOW() - INTERVAL '1 day'),
('EXP-3105',1,'Engineering','Training',18000,CURRENT_DATE - 1,'Backend security training','receipt-exp-3105.pdf','Pending Manager',NOW() - INTERVAL '5 hours');

INSERT INTO expense_approvals (expense_id,approver_name,approver_role,decision,decision_at,comments) VALUES
(1,'Priya Nair','Manager','Pending',NULL,'Reviewing travel policy'),
(2,'Rahul Verma','Manager','Approved',NOW() - INTERVAL '4 days','Business purpose confirmed'),
(2,'Karan Bhat','Finance','Pending',NULL,'Checking software budget'),
(3,'Sameer Joshi','Manager','Approved',NOW() - INTERVAL '1 day','Approved'),
(4,'Nisha Roy','Manager','Rejected',NOW() - INTERVAL '12 hours','Receipt does not include attendee details'),
(5,'Sameer Joshi','Manager','Pending',NULL,'Awaiting review');

-- ---------------------------------------------------------------------------
-- 8. FIELD SERVICE & INSPECTIONS
-- ---------------------------------------------------------------------------

CREATE TABLE service_sites (
    site_id          SERIAL PRIMARY KEY,
    site_code        TEXT UNIQUE NOT NULL,
    site_name        TEXT NOT NULL,
    address          TEXT NOT NULL,
    city             TEXT NOT NULL,
    site_contact     TEXT NOT NULL
);

CREATE TABLE equipment (
    equipment_id     SERIAL PRIMARY KEY,
    asset_code       TEXT UNIQUE NOT NULL,
    site_id          INT NOT NULL REFERENCES service_sites(site_id),
    equipment_name   TEXT NOT NULL,
    manufacturer     TEXT,
    model_number     TEXT,
    installation_date DATE,
    equipment_status TEXT NOT NULL CHECK (equipment_status IN ('Operational','Maintenance Due','Out of Service'))
);

CREATE TABLE inspections (
    inspection_id    SERIAL PRIMARY KEY,
    inspection_number TEXT UNIQUE NOT NULL,
    equipment_id     INT NOT NULL REFERENCES equipment(equipment_id),
    inspector_name   TEXT NOT NULL,
    inspection_date  DATE NOT NULL,
    overall_result   TEXT NOT NULL CHECK (overall_result IN ('Pass','Fail','Needs Review')),
    severity         TEXT NOT NULL CHECK (severity IN ('Low','Medium','High','Critical')),
    remarks          TEXT,
    corrective_action TEXT,
    supervisor_status TEXT NOT NULL CHECK (supervisor_status IN ('Pending','Reviewed','Action Required'))
);

CREATE TABLE inspection_checklist (
    checklist_id     SERIAL PRIMARY KEY,
    inspection_id    INT NOT NULL REFERENCES inspections(inspection_id),
    check_item       TEXT NOT NULL,
    response         TEXT NOT NULL CHECK (response IN ('Pass','Fail','Not Applicable')),
    is_critical      BOOLEAN NOT NULL DEFAULT FALSE,
    remarks          TEXT
);

INSERT INTO service_sites (site_code,site_name,address,city,site_contact) VALUES
('SITE-MUM-01','Mumbai Fulfilment Centre','Plot 18, MIDC Andheri East','Mumbai','Rahul Verma'),
('SITE-PUN-02','Pune Assembly Unit','Phase 2, Chakan Industrial Area','Pune','Kavya Rao'),
('SITE-BLR-03','Bengaluru Office','Outer Ring Road, Mahadevapura','Bengaluru','Ishita Menon');

INSERT INTO equipment (asset_code,site_id,equipment_name,manufacturer,model_number,installation_date,equipment_status) VALUES
('EQP-1001',1,'Conveyor Belt A','MoveTech','CV-220',CURRENT_DATE - 900,'Operational'),
('EQP-1002',1,'Industrial Label Printer','PrintWorks','LP-80',CURRENT_DATE - 500,'Maintenance Due'),
('EQP-2001',2,'Hydraulic Press 1','ForceMax','HP-500',CURRENT_DATE - 1200,'Operational'),
('EQP-3001',3,'Backup Generator','PowerGrid','DG-120',CURRENT_DATE - 700,'Out of Service');

INSERT INTO inspections (inspection_number,equipment_id,inspector_name,inspection_date,overall_result,severity,remarks,corrective_action,supervisor_status) VALUES
('INS-6001',1,'Kavya Rao',CURRENT_DATE - 1,'Pass','Low','Belt alignment within tolerance','Continue routine monitoring','Reviewed'),
('INS-6002',2,'Adil Khan',CURRENT_DATE,'Fail','High','Print quality inconsistent and feed roller worn','Replace feed roller and recalibrate','Action Required'),
('INS-6003',3,'Rahul Verma',CURRENT_DATE - 2,'Pass','Low','Hydraulic pressure stable','No action required','Reviewed'),
('INS-6004',4,'Ishita Menon',CURRENT_DATE - 1,'Fail','Critical','Generator failed startup test','Raise urgent maintenance work order','Pending');

INSERT INTO inspection_checklist (inspection_id,check_item,response,is_critical,remarks) VALUES
(1,'Safety guard secure','Pass',TRUE,'Guard locked correctly'),
(1,'Emergency stop functional','Pass',TRUE,'Test successful'),
(1,'Unusual vibration','Pass',FALSE,'No abnormal vibration'),
(2,'Print head condition','Pass',FALSE,'Head clean'),
(2,'Feed roller condition','Fail',TRUE,'Visible wear on roller'),
(2,'Emergency stop functional','Pass',TRUE,'Test successful'),
(3,'Hydraulic pressure','Pass',TRUE,'Within operating range'),
(3,'Oil leakage','Pass',TRUE,'No leakage observed'),
(4,'Generator startup test','Fail',TRUE,'Unit did not start'),
(4,'Fuel level','Pass',FALSE,'Fuel level adequate');

-- ---------------------------------------------------------------------------
-- 9. ORDER MANAGEMENT & FULFILMENT
-- ---------------------------------------------------------------------------

CREATE TABLE order_customers (
    customer_id      SERIAL PRIMARY KEY,
    customer_code    TEXT UNIQUE NOT NULL,
    customer_name    TEXT NOT NULL,
    email            TEXT NOT NULL,
    phone            TEXT,
    city             TEXT NOT NULL
);

CREATE TABLE sales_orders (
    order_id         SERIAL PRIMARY KEY,
    order_number     TEXT UNIQUE NOT NULL,
    customer_id      INT NOT NULL REFERENCES order_customers(customer_id),
    order_date       TIMESTAMPTZ NOT NULL,
    expected_delivery DATE NOT NULL,
    order_status     TEXT NOT NULL CHECK (order_status IN ('New','Confirmed','Processing','Shipped','Delivered','Cancelled','Returned')),
    payment_status   TEXT NOT NULL CHECK (payment_status IN ('Pending','Paid','Failed','Refunded')),
    fulfilment_status TEXT NOT NULL CHECK (fulfilment_status IN ('Unallocated','Picking','Packed','Shipped','Delivered','Exception','Returned')),
    shipping_city    TEXT NOT NULL,
    total_amount     NUMERIC(14,2) NOT NULL,
    exception_reason TEXT
);

CREATE TABLE sales_order_items (
    order_item_id    SERIAL PRIMARY KEY,
    order_id         INT NOT NULL REFERENCES sales_orders(order_id),
    product_id       INT NOT NULL REFERENCES products(product_id),
    quantity         INT NOT NULL CHECK (quantity > 0),
    unit_price       NUMERIC(12,2) NOT NULL,
    line_total       NUMERIC(14,2) NOT NULL
);

CREATE TABLE shipments (
    shipment_id      SERIAL PRIMARY KEY,
    order_id         INT NOT NULL REFERENCES sales_orders(order_id),
    carrier          TEXT NOT NULL,
    tracking_number  TEXT UNIQUE NOT NULL,
    shipped_at       TIMESTAMPTZ,
    delivered_at     TIMESTAMPTZ,
    shipment_status  TEXT NOT NULL CHECK (shipment_status IN ('Label Created','In Transit','Delivered','Delayed','Delivery Exception','Returned')),
    last_location    TEXT
);

CREATE TABLE order_returns (
    return_id        SERIAL PRIMARY KEY,
    order_id         INT NOT NULL REFERENCES sales_orders(order_id),
    return_number    TEXT UNIQUE NOT NULL,
    requested_at     TIMESTAMPTZ NOT NULL,
    return_reason    TEXT NOT NULL,
    return_status    TEXT NOT NULL CHECK (return_status IN ('Requested','Approved','Rejected','Picked Up','Refunded')),
    refund_amount    NUMERIC(14,2)
);

INSERT INTO order_customers (customer_code,customer_name,email,phone,city) VALUES
('CUS-001','Aarohi Retail Pvt Ltd','procurement@aarohiretail.example','+91-70000-30001','Mumbai'),
('CUS-002','BluePeak Stores','ops@bluepeak.example','+91-70000-30002','Bengaluru'),
('CUS-003','Cedar & Co','orders@cedarco.example','+91-70000-30003','Pune'),
('CUS-004','Delta Workspace','admin@deltaworkspace.example','+91-70000-30004','Hyderabad'),
('CUS-005','Evergreen Supplies','buying@evergreen.example','+91-70000-30005','Chennai');

INSERT INTO sales_orders (order_number,customer_id,order_date,expected_delivery,order_status,payment_status,fulfilment_status,shipping_city,total_amount,exception_reason) VALUES
('ORD-8001',1,NOW() - INTERVAL '6 days',CURRENT_DATE - 1,'Shipped','Paid','Shipped','Mumbai',136000,NULL),
('ORD-8002',2,NOW() - INTERVAL '4 days',CURRENT_DATE + 1,'Processing','Paid','Picking','Bengaluru',29000,NULL),
('ORD-8003',3,NOW() - INTERVAL '8 days',CURRENT_DATE - 3,'Processing','Paid','Exception','Pune',16400,'Carrier pickup missed expected window'),
('ORD-8004',4,NOW() - INTERVAL '2 days',CURRENT_DATE + 3,'Confirmed','Pending','Unallocated','Hyderabad',76000,'Payment confirmation pending'),
('ORD-8005',5,NOW() - INTERVAL '12 days',CURRENT_DATE - 5,'Returned','Refunded','Returned','Chennai',18000,'Customer requested return due to damaged packaging');

INSERT INTO sales_order_items (order_id,product_id,quantity,unit_price,line_total) VALUES
(1,1,2,68000,136000),
(2,2,2,14500,29000),
(3,3,2,8200,16400),
(4,1,1,68000,68000),
(4,6,4,2000,8000),
(5,6,10,1800,18000);

INSERT INTO shipments (order_id,carrier,tracking_number,shipped_at,delivered_at,shipment_status,last_location) VALUES
(1,'BlueDart','BD-TRK-8001',NOW() - INTERVAL '4 days',NULL,'In Transit','Navi Mumbai Hub'),
(3,'Delhivery','DL-TRK-8003',NULL,NULL,'Delayed','Pune Origin Facility'),
(5,'Ecom Express','EC-TRK-8005',NOW() - INTERVAL '10 days',NOW() - INTERVAL '7 days','Returned','Chennai Returns Centre');

INSERT INTO order_returns (order_id,return_number,requested_at,return_reason,return_status,refund_amount) VALUES
(5,'RET-8105',NOW() - INTERVAL '9 days','Damaged packaging','Refunded',18000);

-- ---------------------------------------------------------------------------
-- 10. HR LEAVE & WORKFORCE OPERATIONS
-- ---------------------------------------------------------------------------

CREATE TABLE leave_balances (
    leave_balance_id SERIAL PRIMARY KEY,
    employee_id      INT NOT NULL REFERENCES employees(employee_id),
    leave_type       TEXT NOT NULL CHECK (leave_type IN ('Annual','Sick','Personal')),
    total_days       NUMERIC(5,1) NOT NULL,
    used_days        NUMERIC(5,1) NOT NULL DEFAULT 0,
    UNIQUE(employee_id,leave_type)
);

CREATE TABLE leave_requests (
    leave_request_id SERIAL PRIMARY KEY,
    request_number   TEXT UNIQUE NOT NULL,
    employee_id      INT NOT NULL REFERENCES employees(employee_id),
    leave_type       TEXT NOT NULL CHECK (leave_type IN ('Annual','Sick','Personal')),
    start_date       DATE NOT NULL,
    end_date         DATE NOT NULL,
    days_requested   NUMERIC(5,1) NOT NULL,
    reason           TEXT,
    request_status   TEXT NOT NULL CHECK (request_status IN ('Pending','Approved','Rejected','Cancelled')),
    approver_name    TEXT,
    submitted_at     TIMESTAMPTZ NOT NULL,
    CHECK (end_date >= start_date)
);

INSERT INTO leave_balances (employee_id,leave_type,total_days,used_days) VALUES
(1,'Annual',18,2),(1,'Sick',8,0),(1,'Personal',3,0),
(2,'Annual',20,8),(2,'Sick',8,1),(2,'Personal',3,1),
(3,'Annual',18,0),(3,'Sick',8,1),(3,'Personal',3,0),
(4,'Annual',20,12),(4,'Sick',8,2),(4,'Personal',3,1),
(5,'Annual',18,6),(5,'Sick',8,2),(5,'Personal',3,0);

INSERT INTO leave_requests (request_number,employee_id,leave_type,start_date,end_date,days_requested,reason,request_status,approver_name,submitted_at) VALUES
('LV-4101',2,'Annual',CURRENT_DATE + 5,CURRENT_DATE + 7,3,'Family commitment','Pending','Priya Nair',NOW() - INTERVAL '1 day'),
('LV-4102',4,'Annual',CURRENT_DATE - 15,CURRENT_DATE - 13,3,'Personal travel','Approved','Sameer Joshi',NOW() - INTERVAL '20 days'),
('LV-4103',5,'Sick',CURRENT_DATE + 1,CURRENT_DATE + 2,2,'Medical appointment','Pending','Nisha Roy',NOW() - INTERVAL '3 hours'),
('LV-4104',1,'Annual',CURRENT_DATE + 20,CURRENT_DATE + 24,5,'Planned vacation','Approved','Sameer Joshi',NOW() - INTERVAL '4 days'),
('LV-4105',3,'Personal',CURRENT_DATE + 2,CURRENT_DATE + 2,1,'Personal errand','Rejected','Karan Bhat',NOW() - INTERVAL '2 days');

-- ---------------------------------------------------------------------------
-- DEMO-FRIENDLY VIEWS
-- ---------------------------------------------------------------------------

CREATE VIEW v_inventory_availability AS
SELECT p.product_id, p.sku, p.product_name, p.category,
       w.warehouse_code, w.warehouse_name, w.city,
       s.quantity_on_hand, s.quantity_reserved,
       (s.quantity_on_hand - s.quantity_reserved) AS available_quantity,
       p.reorder_threshold,
       CASE
         WHEN (s.quantity_on_hand - s.quantity_reserved) <= p.reorder_threshold THEN 'Low Stock'
         ELSE 'In Stock'
       END AS stock_status,
       s.bin_location
FROM inventory_stock s
JOIN products p ON p.product_id = s.product_id
JOIN warehouses w ON w.warehouse_id = s.warehouse_id;

CREATE VIEW v_order_exceptions AS
SELECT so.order_number, oc.customer_name, so.order_date, so.expected_delivery,
       so.order_status, so.payment_status, so.fulfilment_status,
       so.shipping_city, so.total_amount, so.exception_reason
FROM sales_orders so
JOIN order_customers oc ON oc.customer_id = so.customer_id
WHERE so.fulfilment_status = 'Exception'
   OR so.payment_status = 'Pending'
   OR (so.expected_delivery < CURRENT_DATE AND so.order_status NOT IN ('Delivered','Cancelled','Returned'));

CREATE VIEW v_inactive_opportunities AS
SELECT o.opportunity_id, o.opportunity_name, a.account_name,
       o.deal_value, o.sales_owner, o.stage, o.last_activity_at,
       (CURRENT_DATE - o.last_activity_at::date) AS inactive_days
FROM opportunities o
JOIN accounts a ON a.account_id = o.account_id
WHERE o.stage NOT IN ('Closed Won','Closed Lost')
  AND o.last_activity_at < NOW() - INTERVAL '14 days';

CREATE VIEW v_open_ticket_queue AS
SELECT t.ticket_number, t.customer_name, t.subject, t.category, t.priority,
       t.ticket_status, t.assigned_to, t.created_at, t.due_at,
       a.health_status AS account_health
FROM support_tickets t
LEFT JOIN accounts a ON a.account_id = t.account_id
WHERE t.ticket_status NOT IN ('Resolved','Closed');

CREATE VIEW v_resource_utilization AS
SELECT employee_name, team_name, weekly_capacity_hours, allocated_hours,
       ROUND((allocated_hours / NULLIF(weekly_capacity_hours,0)) * 100,1) AS utilization_percent,
       CASE WHEN allocated_hours > weekly_capacity_hours THEN 'Over Capacity'
            WHEN allocated_hours >= weekly_capacity_hours * 0.9 THEN 'Near Capacity'
            ELSE 'Available' END AS capacity_status
FROM resource_capacity;

-- Helpful indexes for common demo searches and joins
CREATE INDEX idx_opportunities_last_activity ON opportunities(last_activity_at);
CREATE INDEX idx_tickets_status_priority ON support_tickets(ticket_status,priority);
CREATE INDEX idx_orders_status_date ON sales_orders(order_status,order_date);
CREATE INDEX idx_stock_product_warehouse ON inventory_stock(product_id,warehouse_id);
CREATE INDEX idx_requisitions_status ON purchase_requisitions(request_status);
CREATE INDEX idx_leave_requests_dates ON leave_requests(start_date,end_date);

-- Quick sanity-check counts (shown when the script is run in psql)
SELECT 'accounts' AS table_name, COUNT(*) AS row_count FROM accounts
UNION ALL SELECT 'opportunities', COUNT(*) FROM opportunities
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'support_tickets', COUNT(*) FROM support_tickets
UNION ALL SELECT 'vendors', COUNT(*) FROM vendors
UNION ALL SELECT 'purchase_orders', COUNT(*) FROM purchase_orders
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'sales_orders', COUNT(*) FROM sales_orders
UNION ALL SELECT 'inspections', COUNT(*) FROM inspections
UNION ALL SELECT 'leave_requests', COUNT(*) FROM leave_requests
ORDER BY table_name;

-- End of DronaHQ MCP demo seed.
