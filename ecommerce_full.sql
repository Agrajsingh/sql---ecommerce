-- ============================================================
-- SQL Task: Simple E-commerce System
-- ============================================================

-- 1. Create the database named ecommerce
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- 2. Create the three tables: customers, orders, and products
-- Table: customers
CREATE TABLE IF NOT EXISTS customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    address TEXT NOT NULL
);

-- Table: products
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    description TEXT
);

-- Table: orders
-- Note: Initially including product_id to facilitate queries before normalization.
CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT, 
    order_date DATE NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- ============================================================
-- 3. Insert sample data into the tables
-- ============================================================

-- Reset tables (optional, used for clean setup)
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE orders;
TRUNCATE TABLE products;
TRUNCATE TABLE customers;
SET FOREIGN_KEY_CHECKS = 1;

-- Insert customers
INSERT INTO customers (name, email, address) VALUES
('Alice Johnson', 'alice@example.com', '123 Maple St, Springfield, IL'),
('Bob Smith', 'bob@example.com', '456 Oak Ave, Riverside, CA'),
('Charlie Brown', 'charlie@example.com', '789 Pine Ln, Laketown, NY'),
('David Wilson', 'david@example.com', '321 Elm Rd, Mapleton, TX'),
('Eve Adams', 'eve@example.com', '654 Birch Dr, Hillcrest, FL');

-- Insert products
INSERT INTO products (name, price, description) VALUES
('Product A', 100.00, 'High-quality electronic device'),
('Product B', 150.00, 'Essential home appliance'),
('Product C', 50.00, 'Compact kitchen accessory'),
('Product D', 200.00, 'Premium office chair'),
('Product E', 25.00, 'Wireless charging pad');

-- Insert orders
-- Including recent (last 30 days) and old orders
INSERT INTO orders (customer_id, product_id, order_date, total_amount) VALUES
(1, 1, CURDATE(), 250.00), -- Alice ordered Product A recently
(2, 2, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 150.00), -- Bob ordered 10 days ago
(3, 3, DATE_SUB(CURDATE(), INTERVAL 45 DAY), 50.00), -- Charlie ordered 45 days ago
(4, 1, CURDATE(), 300.00), -- David ordered Product A recently
(5, 5, DATE_SUB(CURDATE(), INTERVAL 20 DAY), 180.00), -- Eve ordered 20 days ago
(1, 2, DATE_SUB(CURDATE(), INTERVAL 5 DAY), 200.00); -- Alice second order

-- ============================================================
-- 4. Queries to Write
-- ============================================================

-- Q1: Retrieve all customers who have placed an order in the last 30 days.
-- Join with distinct to avoid duplicate customer records.
SELECT DISTINCT c.* 
FROM customers c 
JOIN orders o ON c.id = o.customer_id 
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY);

-- Q2: Get the total amount of all orders placed by each customer.
-- Use LEFT JOIN to show customers even if they haven't ordered yet.
SELECT c.name, COALESCE(SUM(o.total_amount), 0) AS total_spent 
FROM customers c 
LEFT JOIN orders o ON c.id = o.customer_id 
GROUP BY c.id, c.name;

-- Q3: Update the price of Product C to 45.00.
UPDATE products 
SET price = 45.00 
WHERE name = 'Product C';

-- Q4: Add a new column discount to the products table.
ALTER TABLE products 
ADD COLUMN discount DECIMAL(5, 2) DEFAULT 0.00;

-- Q5: Retrieve the top 3 products with the highest price.
SELECT * 
FROM products 
ORDER BY price DESC 
LIMIT 3;

-- Q6: Get the names of customers who have ordered Product A.
-- Join customers -> orders (linked by product_id).
SELECT DISTINCT c.name 
FROM customers c 
JOIN orders o ON c.id = o.customer_id 
JOIN products p ON o.product_id = p.id 
WHERE p.name = 'Product A';

-- Q7: Join orders and customers table to retrieve customer's name and order date.
SELECT c.name, o.order_date 
FROM customers c 
JOIN orders o ON c.id = o.customer_id;

-- Q8: Retrieve orders with a total amount greater than 150.00.
SELECT * 
FROM orders 
WHERE total_amount > 150.00;

-- Q9: Normalize - create separate order_items table and update schema.
-- 1. Create the new order_items table
CREATE TABLE IF NOT EXISTS order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT DEFAULT 1,
    unit_price DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- 2. Migrate existing data from orders to order_items
INSERT INTO order_items (order_id, product_id, unit_price)
SELECT id, product_id, total_amount FROM orders WHERE product_id IS NOT NULL;

-- 3. (Optional) Cleanup original orders table by removing product_id 
-- ALTER TABLE orders DROP FOREIGN KEY orders_ibfk_2; -- Use actual constraint name
-- ALTER TABLE orders DROP COLUMN product_id;

-- Q10: Retrieve the average total of all orders.
SELECT AVG(total_amount) AS average_order_total 
FROM orders;
