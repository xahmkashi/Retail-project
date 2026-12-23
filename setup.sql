CREATE TABLE customers (
    customer_id   INTEGER PRIMARY KEY,
    customer_name VARCHAR(150),
    region        VARCHAR(50),
    segment       VARCHAR(50),
    signup_date   DATE
);

CREATE TABLE products (
    product_id   INTEGER PRIMARY KEY,
    product_name VARCHAR(150),
    category     VARCHAR(100),
    unit_price   NUMERIC(12,2)
);

CREATE TABLE orders (
    order_id      INTEGER PRIMARY KEY,
    order_date    DATE,
    customer_id   INTEGER REFERENCES customers(customer_id),
    product_id   INTEGER REFERENCES products(product_id),
    quantity      INTEGER,
    unit_price    INTEGER,
    discount_rate FLOAT,
    total_amount  NUMERIC(14,2),
    order_status  VARCHAR(30),
    sales_channel VARCHAR(30)
);
