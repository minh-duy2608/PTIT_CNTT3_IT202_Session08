DROP DATABASE IF EXISTS online_sales_db;
CREATE DATABASE online_sales_db;
USE online_sales_db;

/* ================================
   2. TẠO BẢNG CUSTOMERS
================================ */
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(10) NOT NULL UNIQUE
);

/* ================================
   3. TẠO BẢNG CATEGORIES
================================ */
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(255) NOT NULL UNIQUE
);

/* ================================
   4. TẠO BẢNG PRODUCTS
================================ */
CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(255) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0),
    category_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

/* ================================
   5. TẠO BẢNG ORDERS
================================ */
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pending', 'Completed', 'Cancel') DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

/* ================================
   6. TẠO BẢNG ORDER_ITEMS
================================ */
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

/* ================================
   7. INSERT DỮ LIỆU CUSTOMERS
================================ */
INSERT INTO customers (customer_name, email, phone) VALUES
('Nguyễn Văn An', 'an@gmail.com', '0900000001'),
('Trần Thị Bình', 'binh@gmail.com', '0900000002'),
('Lê Văn Cường', 'cuong@gmail.com', '0900000003'),
('Phạm Thị Dung', 'dung@gmail.com', '0900000004'),
('Hoàng Văn Em', 'em@gmail.com', '0900000005');

/* ================================
   8. INSERT DỮ LIỆU CATEGORIES
================================ */
INSERT INTO categories (category_name) VALUES
('Điện thoại'),
('Laptop'),
('Phụ kiện'),
('Đồng hồ');

/* ================================
   9. INSERT DỮ LIỆU PRODUCTS
================================ */
INSERT INTO products (product_name, price, category_id) VALUES
('iPhone 15', 25000000, 1),
('Samsung S23', 20000000, 1),
('MacBook Pro M2', 42000000, 2),
('Dell XPS 13', 35000000, 2),
('Tai nghe AirPods', 4500000, 3),
('Chuột Logitech', 1200000, 3),
('Apple Watch Series 9', 12000000, 4),
('Samsung Galaxy Watch', 9000000, 4);

/* ================================
   10. INSERT DỮ LIỆU ORDERS
================================ */
INSERT INTO orders (customer_id, order_date, status) VALUES
(1, '2024-11-01 10:00:00', 'Completed'),
(1, '2024-11-05 14:30:00', 'Completed'),
(2, '2024-11-02 09:15:00', 'Pending'),
(3, '2024-11-03 16:45:00', 'Completed'),
(4, '2024-11-04 11:20:00', 'Cancel');

/* ================================
   11. INSERT DỮ LIỆU ORDER_ITEMS
================================ */
INSERT INTO order_items (order_id, product_id, quantity) VALUES
(1, 1, 1),
(1, 5, 2),

(2, 3, 1),
(2, 6, 1),

(3, 2, 1),
(3, 5, 1),

(4, 4, 1),
(4, 8, 2),

(5, 7, 1);

SELECT * 
FROM categories;

SELECT * 
FROM orders
WHERE status = 'Completed';

SELECT product_id, product_name, price
FROM products
ORDER BY price DESC;

SELECT product_id, product_name, price
FROM products
ORDER BY price DESC
LIMIT 5 OFFSET 2;

SELECT 
    p.product_id,
    p.product_name,
    p.price,
    c.category_name
FROM products p
JOIN categories c 
ON p.category_id = c.category_id;

SELECT 
    o.order_id,
    o.order_date,
    c.customer_name,
    o.status
FROM orders o
JOIN customers c 
ON o.customer_id = c.customer_id;

SELECT 
    o.order_id,
    SUM(oi.quantity) AS total_quantity
FROM orders o
JOIN order_items oi 
ON o.order_id = oi.order_id
GROUP BY o.order_id;

SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
LEFT JOIN orders o 
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;

SELECT 
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o 
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) >= 2;

SELECT 
    c.category_name,
    AVG(p.price) AS avg_price,
    MIN(p.price) AS min_price,
    MAX(p.price) AS max_price
FROM categories c
JOIN products p 
ON c.category_id = p.category_id
GROUP BY c.category_name;

SELECT product_id, product_name, price
FROM products
WHERE price > (
    SELECT AVG(price) 
    FROM products
);

SELECT *
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT customer_id
    FROM orders
);

SELECT order_id
FROM order_items
GROUP BY order_id
HAVING SUM(quantity) = (
    SELECT MAX(total_qty)
    FROM (
        SELECT SUM(quantity) AS total_qty
        FROM order_items
        GROUP BY order_id
    ) AS temp
);

SELECT DISTINCT c.customer_name
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE p.category_id = (
    SELECT category_id
    FROM products
    GROUP BY category_id
    ORDER BY AVG(price) DESC
    LIMIT 1
);

SELECT 
    customer_id,
    SUM(total_quantity) AS total_products
FROM (
    SELECT 
        o.customer_id,
        SUM(oi.quantity) AS total_quantity
    FROM orders o
    JOIN order_items oi 
    ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.customer_id
) AS temp
GROUP BY customer_id;

SELECT *
FROM products
WHERE price = (
    SELECT MAX(price)
    FROM products
);


select c.customer_id , c.customer_name
from customers c
join orders o 
on c.customer_id = o.customer_id 
group by c.customer_id , c.customer_name 
having count(o.order_id) >= 2;

