CREATE DATABASE IF NOT EXISTS ecommerce_leakage;
USE ecommerce_leakage;

-- 1. Products table
CREATE TABLE products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_cost_inr DECIMAL(10, 2) NOT NULL,
    list_price_inr DECIMAL(10, 2) NOT NULL
);

-- 2. Orders table
CREATE TABLE orders (
    order_id VARCHAR(15) PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id VARCHAR(15) NOT NULL,
    product_id VARCHAR(10) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    payment_mode VARCHAR(20) NOT NULL,
    quantity INT NOT NULL,
    discount_pct DECIMAL(5, 2) NOT NULL,
    net_sales_inr DECIMAL(10, 2) NOT NULL,
    shipping_cost_inr DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 3. Returns table
CREATE TABLE returns (
    return_id VARCHAR(15) PRIMARY KEY,
    order_id VARCHAR(15) NOT NULL,
    return_date DATE NOT NULL,
    return_reason VARCHAR(100) NOT NULL,
    refund_amount_inr DECIMAL(10, 2) NOT NULL,
    reverse_logistics_cost_inr DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);