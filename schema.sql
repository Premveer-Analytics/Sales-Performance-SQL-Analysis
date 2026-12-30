-- Sales Performance & Returns Analysis: table definitions
-- Load each CSV in /data into the table with the same name.

CREATE TABLE customers (
    customer_id   VARCHAR(10) PRIMARY KEY,
    customer_name VARCHAR(100),
    city          VARCHAR(50),
    region        VARCHAR(10),     -- North / South / East / West
    segment       VARCHAR(20),     -- Consumer / Corporate / Small Business
    signup_date   DATE
);

CREATE TABLE products (
    product_id   VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100),
    category     VARCHAR(30),      -- Electronics / Home / Fashion / Grocery
    unit_price   DECIMAL(10,2),    -- list price in INR
    unit_cost    DECIMAL(10,2)     -- landed cost in INR
);

CREATE TABLE orders (
    order_id       VARCHAR(10) PRIMARY KEY,
    customer_id    VARCHAR(10) REFERENCES customers(customer_id),
    order_date     DATE,
    channel        VARCHAR(20),    -- Website / Mobile App / Marketplace
    payment_method VARCHAR(20),    -- UPI / Card / COD / Wallet
    status         VARCHAR(20)     -- Delivered / Returned / Cancelled
);

CREATE TABLE order_items (
    order_id     VARCHAR(10) REFERENCES orders(order_id),
    product_id   VARCHAR(10) REFERENCES products(product_id),
    quantity     INT,
    unit_price   DECIMAL(10,2),
    discount_pct DECIMAL(5,2),
    PRIMARY KEY (order_id, product_id)
);
