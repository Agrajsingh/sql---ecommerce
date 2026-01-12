/*
    E-commerce Database Task
    
    1. Create database ecommerce
    2. Create tables: customers, orders, products
    3. Insert sample data
    4. Execute requested queries
*/

-- 1. Create a database named ecommerce.
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- 2. Create three tables: customers, orders, and products.

-- Table: customers
CREATE TABLE IF NOT EXISTS customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    address TEXT
);

-- Table: products
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    description TEXT
);

-- Table: orders
-- Note: Added product_id initially to satisfy Query #6 logic before normalization
CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT, -- Temporary column for the initial schema
    order_date DATE NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT fk_orders_products FOREIGN KEY (product_id) REFERENCES products(id)
);

-- 3. Insert some sample data into the tables.

-- Insert Customers
INSERT INTO customers (name, email, address) VALUES
('John Doe', 'john@example.com', '123 Elm St, NY'),
('Jane Smith', 'jane@example.com', '456 Oak Ave, CA'),
('Alice Brown', 'alice@example.com', '789 Pine Rd, TX'),
('Bob White', 'bob@example.com', '321 Maple Dr, FL');

-- Insert Products
INSERT INTO products (name, price, description) VALUES
('Product A', 50.00, 'Description for Product A'),
('Product B', 30.00, 'Description for Product B'),
('Product C', 40.00, 'Description for Product C'),
('Product D', 100.00, 'Description for Product D'),
('Product E', 200.00, 'Description for Product E');

-- Insert Orders
-- Using specific dates to test "last 30 days"
INSERT INTO orders (customer_id, product_id, order_date, total_amount) VALUES
(1, 1, CURDATE(), 50.00),                 -- John bought Product A (Today)
(2, 2, CURDATE() - INTERVAL 5 DAY, 30.00), -- Jane bought Product B
(1, 3, CURDATE() - INTERVAL 40 DAY, 40.00),-- John bought Product C (Old order)
(3, 1, CURDATE() - INTERVAL 10 DAY, 150.00), -- Alice bought Product A (qty 3 implied by price? or just high total)
(4, 4, CURDATE(), 100.00),                 -- Bob bought Product D
(2, 5, CURDATE(), 200.00);                 -- Jane bought Product E

-- ==========================================
-- QUERIES
-- ==========================================

-- 1. Retrieve all customers who have placed an order in the last 30 days.
SELECT DISTINCT c.*
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= CURDATE() - INTERVAL 30 DAY;

-- 2. Get the total amount of all orders placed by each customer.
SELECT c.name, SUM(o.total_amount) as total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name;

-- 3. Update the price of Product C to 45.00.
UPDATE products
SET price = 45.00
WHERE name = 'Product C';

-- 4. Add a new column discount to the products table.
ALTER TABLE products
ADD COLUMN discount DECIMAL(5, 2) DEFAULT 0.00;

-- 5. Retrieve the top 3 products with the highest price.
SELECT *
FROM products
ORDER BY price DESC
LIMIT 3;

-- 6. Get the names of customers who have ordered Product A.
SELECT DISTINCT c.name
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN products p ON o.product_id = p.id
WHERE p.name = 'Product A';

-- 7. Join the orders and customers tables to retrieve the customer's name and order date for each order.
SELECT c.name, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.id;

-- 8. Retrieve the orders with a total amount greater than 150.00.
SELECT *
FROM orders
WHERE total_amount > 150.00;

-- 9. Normalize the database by creating a separate table for order_items and updating the orders table.
--    We will create order_items, migrate the data from the 'product_id' column in orders, and then remove product_id from orders.
--    NOTE: Standard normalization involves Order Items referencing Orders (Many-to-One), not Orders referencing Items.
--    I will proceed with the standard approach: order_items table with foreign keys to orders and products.

CREATE TABLE IF NOT EXISTS order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT DEFAULT 1,
    price DECIMAL(10, 2), -- Storing price at time of purchase is best practice
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- Migrate data: Insert existing product links from orders into order_items
INSERT INTO order_items (order_id, product_id, price)
SELECT id, product_id, total_amount -- Assuming 1 item per order for the initial data
FROM orders
WHERE product_id IS NOT NULL;

-- Post-migration cleanup: Remove the product_id column from orders as it's now in order_items
ALTER TABLE orders
DROP FOREIGN KEY fk_orders_products; -- Dropping FK constraint using the explicit name
ALTER TABLE orders
DROP COLUMN product_id;

-- 10. Retrieve the average total of all orders.
SELECT AVG(total_amount) as average_order_value
FROM orders;
