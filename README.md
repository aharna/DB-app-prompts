# DronaHQ MCP Showcase — PostgreSQL Demo Database

A resettable PostgreSQL seed database for the **DronaHQ MCP Ops App Prompt Pack**. It gives workshop participants a shared set of fictional business records to use when building operational apps with Claude and DronaHQ MCP.

The dataset covers all 10 app concepts in the prompt pack: CRM, IT asset management, customer success, project delivery, procurement, inventory, finance, field inspections, order fulfilment, and HR leave management.

## What's included

The seed script creates a dedicated PostgreSQL schema named `dronahq_demo`, containing **37 tables** and **5 reporting views**, with fictional sample records.

| App concept | Main data |
|---|---|
| AI CRM & Sales Operations | Accounts, contacts, opportunities, CRM activities |
| IT Asset & Employee Onboarding | Employees, IT assets, asset allocations, onboarding tasks |
| Customer Success & Escalation | Support tickets, subscriptions, customer interactions |
| Project Delivery & Resource Management | Projects, project tasks, resource capacity |
| Procurement & Vendor Management | Vendors, purchase requisitions, purchase orders, vendor quotes, approval history |
| Inventory & Warehouse Operations | Warehouses, products, inventory stock, stock movements |
| Finance & Expense Approval | Department budgets, expenses, expense approvals |
| Field Service & Inspection | Service sites, equipment, inspections, inspection checklists |
| Order Management & Fulfilment | Order customers, sales orders, order items, shipments, returns |
| HR Leave & Workforce Operations | Leave balances, leave requests |

### Reporting views

The script also creates these views for common dashboard and query scenarios:

| View | What it shows |
|---|---|
| `v_inventory_availability` | On-hand, reserved and available stock, reorder thresholds, and stock status by warehouse |
| `v_order_exceptions` | Orders with fulfilment exceptions, pending payment, or overdue expected delivery |
| `v_inactive_opportunities` | Open opportunities with no activity in the last 14 days |
| `v_open_ticket_queue` | Open support tickets with priority, owner, due date, and account health |
| `v_resource_utilization` | Allocated hours, weekly capacity, utilization percentage, and capacity status |

## Requirements

- PostgreSQL 13 or later
- A PostgreSQL client such as `psql`, pgAdmin, DBeaver, or the Neon/Supabase SQL editor
- A database where you have permission to create and drop schemas

The script is suitable for a local PostgreSQL instance and hosted PostgreSQL services such as Neon and Supabase.

## Quick start

### 1. Create or choose a database

Create a new database for the workshop, or use an existing demo database.

### 2. Download the SQL file

Get [`dronahq_mcp_demo_seed.sql`](./dronahq_mcp_demo_seed.sql) from this repository.

### 3. Run the seed script

Using `psql`:

```bash
psql "$DATABASE_URL" -f dronahq_mcp_demo_seed.sql
```

Or, with a local database:

```bash
psql -h localhost -U postgres -d your_database -f dronahq_mcp_demo_seed.sql
```

You can also open the `.sql` file in pgAdmin, DBeaver, or your provider's SQL editor and execute it.

### 4. Confirm the data is loaded

The script prints row counts for a selection of core tables at the end. You can also run:

```sql
SELECT * FROM dronahq_demo.v_inventory_availability;
SELECT * FROM dronahq_demo.v_order_exceptions;
SELECT * FROM dronahq_demo.v_inactive_opportunities;
SELECT * FROM dronahq_demo.v_open_ticket_queue;
SELECT * FROM dronahq_demo.v_resource_utilization;
```

## Connecting the database to DronaHQ MCP

1. Create a PostgreSQL connection in the environment you use for the DronaHQ MCP showcase.
2. Enter the database host, port, database name, username, and password for your PostgreSQL instance.
3. Configure the connection to use the `dronahq_demo` schema, or qualify table names with `dronahq_demo`.
4. Make the connection available to the MCP tools you plan to use.
5. In Claude, ask it to inspect the available database schema before generating an app or writing queries.

Example prompt for Claude:

> Inspect the PostgreSQL database connected through DronaHQ MCP. Identify the tables, relationships, and reporting views in the `dronahq_demo` schema. Summarize which tables are relevant to an inventory and warehouse operations app. Do not modify any data yet.

**Note:** The SQL script sets `search_path` for the session that runs the script. Database connections opened later may use a different search path. If your connection does not default to `dronahq_demo`, use schema-qualified names such as `dronahq_demo.products` or configure the connection's search path.

## Demo queries

Use these examples to validate the dataset or demonstrate common operational questions.

### Find products that need replenishment

```sql
SELECT sku, product_name, warehouse_name,
       available_quantity, reorder_threshold, stock_status
FROM dronahq_demo.v_inventory_availability
WHERE stock_status = 'Low Stock'
ORDER BY available_quantity;
```

### Find deals inactive for more than 14 days

```sql
SELECT opportunity_name, account_name, deal_value,
       sales_owner, stage, inactive_days
FROM dronahq_demo.v_inactive_opportunities
ORDER BY deal_value DESC;
```

### Review open and high-priority support tickets

```sql
SELECT ticket_number, customer_name, subject,
       priority, ticket_status, assigned_to, due_at
FROM dronahq_demo.v_open_ticket_queue
ORDER BY
  CASE priority
    WHEN 'Critical' THEN 1
    WHEN 'High' THEN 2
    WHEN 'Medium' THEN 3
    ELSE 4
  END,
  created_at;
```

### Identify order exceptions

```sql
SELECT order_number, customer_name, order_status,
       payment_status, fulfilment_status,
       expected_delivery, exception_reason
FROM dronahq_demo.v_order_exceptions
ORDER BY expected_delivery;
```

### Find over-capacity team members

```sql
SELECT employee_name, team_name, allocated_hours,
       weekly_capacity_hours, utilization_percent, capacity_status
FROM dronahq_demo.v_resource_utilization
WHERE capacity_status = 'Over Capacity'
ORDER BY utilization_percent DESC;
```

## Resetting the demo database

You can rerun the seed script whenever you need a clean, consistent dataset.

**Important:** The script starts with:

```sql
DROP SCHEMA IF EXISTS dronahq_demo CASCADE;
```

This drops and recreates the entire `dronahq_demo` schema, including any tables, views, or other objects you have added inside that schema. It does **not** drop other schemas in the database. Do not run it against a schema containing data you need to keep.

## Dataset notes

- All people, organizations, email addresses, phone numbers, orders, and business records are fictional demo data.
- Dates are generated relative to the date the script is run, so examples such as upcoming renewals, overdue tasks, and inactive opportunities remain useful across workshop dates.
- The script uses primary keys, foreign keys, unique constraints, and check constraints to demonstrate relational data and basic data integrity.
- The seed data is intended for demos, prototyping, and workshops—not production use.
- The SQL script does not create PostgreSQL users, grant database permissions, configure network access, or create a DronaHQ MCP connection. Configure those separately in your environment.

## Suggested repository structure

```text
dronahq-mcp-showcase/
├── README.md
└── dronahq_mcp_demo_seed.sql
```

## Troubleshooting

**`permission denied to create schema`**  
Use a database role with permission to create schemas.

**The tables do not appear in my database browser**  
Refresh the schema list and expand `dronahq_demo`. Some clients show only the default schema until refreshed.

**A query says the relation does not exist**  
Use the schema-qualified table name, for example `dronahq_demo.products`, or set the search path for that connection:

```sql
SET search_path TO dronahq_demo, public;
```

**I want to start over**  
Rerun `dronahq_mcp_demo_seed.sql`. Remember that it replaces the existing `dronahq_demo` schema.

---

Built for hands-on workshops and demos with the **DronaHQ MCP Ops App Prompt Pack**.
