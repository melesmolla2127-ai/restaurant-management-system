
# Restaurant Management System

## Project Overview

The Restaurant Management System is a backend application designed to help restaurants manage their daily operations efficiently.

Many restaurants need a reliable way to organize customer information, menu items, orders, and payments. Managing these activities manually can lead to mistakes, duplicated records, and difficulties tracking orders and payments.

This project aims to provide a structured database foundation for managing restaurant operations.

**Target Users:**
- Restaurant administrators
- Waiters
- Kitchen staff
- Restaurant customers

**Main Goal:**

To develop a reliable restaurant management backend that organizes restaurant data and maintains data integrity using PostgreSQL.

## Planned Features

- Customer Management: Store and manage customer information.
- Menu Management: Create, update, and manage food and drink items.
- Order Management: Create customer orders and track their statuses.
- Order Details Management: Connect orders with menu items and maintain quantities and historical prices.
- Payment Management: Record payments, payment methods, and payment statuses.

## Database Design

The database contains five related tables.

### Tables

| Table | Description |
|---|---|
| customers | Stores customer names, phone numbers, email addresses, and registration dates. |
| menu_items | Stores food and drink names, descriptions, categories, prices, and availability. |
| orders | Stores customer orders, order dates, and order statuses. |
| order_items | Connects orders with menu items and stores quantities and historical prices. |
| payments | Stores payment amounts, methods, statuses, and dates. |

### Relationships

1. Customers and Orders (One-to-Many):
   - One customer can place multiple orders.
   - Each order belongs to one customer.

2. Orders and Order Items (One-to-Many):
   - One order can contain multiple order items.
   - Each order item belongs to one order.

3. Menu Items and Order Items (One-to-Many):
   - One menu item can appear in multiple order items.
   - Each order item references one menu item.

4. Orders and Payments (One-to-Many):
   - One order can have multiple payment records.
   - Each payment belongs to one order.

**Many-to-Many Relationship:**

Orders and menu items have a many-to-many relationship.

The `order_items` table acts as a junction table between them.

### Database Relationships Diagram

```text
customers
    |
    | 1 : Many
    |
  orders
    |
    | 1 : Many
    |
 order_items
    |
    | Many : 1
    |
 menu_items

orders
    |
    | 1 : Many
    |
 payments
```

### Data Types and NULL Values

- `BIGINT`: Used for primary and foreign key identifiers.
- `VARCHAR`: Used for names, phone numbers, categories, and statuses.
- `TEXT`: Used for optional item descriptions.
- `NUMERIC(10,2)`: Used for monetary values to avoid floating-point precision problems.
- `INTEGER`: Used for item quantities.
- `BOOLEAN`: Used for menu item availability.
- `TIMESTAMPTZ`: Used for dates and timestamps with time zone information.

Required fields use `NOT NULL`.

Optional fields include:
- Customer email.
- Menu item description.

### Keys and Constraints

**Primary Keys:**
Every table has a primary key to uniquely identify each record.

**Foreign Keys:**
Foreign keys connect related records and prevent references to nonexistent records.

**UNIQUE:**
- Customer phone numbers must be unique.
- Customer email addresses must be unique when provided.
- A menu item can appear only once in an individual order.

**CHECK:**
- Prices and payment amounts must be greater than zero.
- Order quantities must be greater than zero.
- Order statuses must use approved values.
- Payment methods and statuses must use approved values.
- Required text fields cannot contain only whitespace.

**DEFAULT:**
- Customer registration dates use the current timestamp.
- Order dates use the current timestamp.
- New orders have a `pending` status.
- Menu items are available by default.
- New payments have a `pending` status.

**ON DELETE RESTRICT:**

This prevents deleting customers, orders, or menu items when related records exist. It protects historical restaurant transaction records.

### Important Design Decisions

- `order_items` stores `unit_price` so historical order prices remain unchanged when menu prices are updated.
- `order_items` uses a UNIQUE constraint on `order_id` and `menu_item_id` to avoid duplicate item rows within the same order.
- `payments` supports multiple payment records per order, allowing partial payments.

## How to Set Up the Database

1. Install PostgreSQL and open pgAdmin.
2. Create a new empty database named `restaurant_management`.
3. Open Query Tool for the new database.
4. Open the project's `db.sql` file.
5. Copy and execute the complete SQL script.
6. Refresh the database's Schemas → public → Tables.
7. Confirm that all five tables have been created.

## Verification

The following checks should be performed against the newly created database.

**1. Verify Table Creation**

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;
```

Expected: Five tables should be returned.

**2. Verify a Valid Customer Insert**

```sql
INSERT INTO customers (full_name, phone, email)
VALUES ('Test Customer', '0911000001', 'test@example.com')
RETURNING *;
```

Expected: The customer should be inserted successfully.

**3. Verify the UNIQUE Constraint**

```sql
INSERT INTO customers (full_name, phone)
VALUES ('Another Customer', '0911000001');
```

Expected: PostgreSQL should reject the duplicate phone number.

**4. Verify the NOT NULL Constraint**

```sql
INSERT INTO customers (phone)
VALUES ('0911000002');
```

Expected: PostgreSQL should reject the missing customer name.

**5. Verify the Foreign Key Constraint**

```sql
INSERT INTO orders (customer_id)
VALUES (999999);
```

Expected: PostgreSQL should reject the nonexistent customer ID.

**6. Verify the CHECK Constraint**

```sql
INSERT INTO menu_items
    (item_name, category, price)
VALUES
    ('Invalid Food', 'Food', -10.00);
```

Expected: PostgreSQL should reject the negative price.

**Testing Evidence:**

After running these checks in PostgreSQL, record the actual outcomes here.

| Test | Actual result |
|---|---|
| Table creation | Record your result |
| Valid customer insert | Record your result |
| Duplicate phone number | Record your result |
| Missing customer name | Record your result |
| Invalid foreign key | Record your result |
| Negative menu price | Record your result |

## Future Development

In the next development stage, I plan to build the backend using Node.js, Express.js, and Supabase/PostgreSQL.

Planned backend development includes:

- REST API endpoints for managing customers and menu items.
- Order creation and order status management.
- Payment recording and payment tracking.
- Input validation and centralized error handling.
- Authentication and role-based authorization.
- Connecting the backend to a restaurant frontend application.

## Author

**Name:** Meles Molla

**Cohort:** Backend Cohort 2

**Course:** AI-Powered Backend Development

**GitHub:** https://github.com/melesmolla2127-ai

**Repository:** https://github.com/melesmolla2127-ai/restaurant-management-system
