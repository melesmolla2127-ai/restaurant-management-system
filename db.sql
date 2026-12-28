
-- =========================================================
-- PROJECT: RESTAURANT MANAGEMENT SYSTEM
-- DATABASE: PostgreSQL
-- AUTHOR: Meles Molla
-- PURPOSE: Database foundation for a restaurant system
-- =========================================================


-- =========================================================
-- 1. CUSTOMERS
-- Stores customer information.
-- One customer can place many orders.
-- =========================================================

CREATE TABLE customers (
    customer_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    full_name VARCHAR(100) NOT NULL
        CHECK (LENGTH(TRIM(full_name)) > 0),

    phone VARCHAR(20) NOT NULL UNIQUE
        CHECK (LENGTH(TRIM(phone)) > 0),

    -- Email is optional, but duplicate email addresses are not allowed.
    email VARCHAR(150) UNIQUE
        CHECK (email IS NULL OR LENGTH(TRIM(email)) > 0),

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);


-- =========================================================
-- 2. MENU ITEMS
-- Stores available food and drink items.
-- One menu item can appear in many order_items records.
-- =========================================================

CREATE TABLE menu_items (
    menu_item_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    item_name VARCHAR(100) NOT NULL
        CHECK (LENGTH(TRIM(item_name)) > 0),

    description TEXT,

    category VARCHAR(50) NOT NULL
        CHECK (LENGTH(TRIM(category)) > 0),

    price NUMERIC(10, 2) NOT NULL
        CHECK (price > 0),

    is_available BOOLEAN NOT NULL DEFAULT TRUE
);


-- =========================================================
-- 3. ORDERS
-- Stores customer orders.
-- One customer can have multiple orders.
-- ON DELETE RESTRICT protects existing order history.
-- =========================================================

CREATE TABLE orders (
    order_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    customer_id BIGINT NOT NULL,

    order_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (
            status IN (
                'pending',
                'preparing',
                'completed',
                'cancelled'
            )
        ),

    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE RESTRICT
);


-- =========================================================
-- 4. ORDER ITEMS
-- Junction table connecting orders and menu_items.
-- One order can contain multiple menu items.
-- One menu item can appear in multiple orders.
--
-- unit_price preserves the price at the time of ordering.
-- quantity must always be greater than zero.
-- =========================================================

CREATE TABLE order_items (
    order_item_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    order_id BIGINT NOT NULL,

    menu_item_id BIGINT NOT NULL,

    quantity INTEGER NOT NULL
        CHECK (quantity > 0),

    unit_price NUMERIC(10, 2) NOT NULL
        CHECK (unit_price > 0),

    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_order_items_menu_item
        FOREIGN KEY (menu_item_id)
        REFERENCES menu_items(menu_item_id)
        ON DELETE RESTRICT,

    -- Each menu item appears only once per order.
    -- Multiple quantities are stored in the quantity column.
    CONSTRAINT unique_order_menu_item
        UNIQUE (order_id, menu_item_id)
);


-- =========================================================
-- 5. PAYMENTS
-- Stores payments associated with customer orders.
-- An order can have multiple payment records,
-- supporting partial payments.
-- =========================================================

CREATE TABLE payments (
    payment_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    order_id BIGINT NOT NULL,

    amount NUMERIC(10, 2) NOT NULL
        CHECK (amount > 0),

    payment_method VARCHAR(30) NOT NULL
        CHECK (
            payment_method IN (
                'cash',
                'card',
                'bank_transfer',
                'mobile_money'
            )
        ),

    payment_status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (
            payment_status IN (
                'pending',
                'completed',
                'failed'
            )
        ),

    payment_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON DELETE RESTRICT
);


-- =========================================================
-- END OF DATABASE SCHEMA
-- =========================================================
