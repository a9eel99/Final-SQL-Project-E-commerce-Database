
-- Part 1: Database Design

CREATE DATABASE ecommerce_demo;
USE ecommerce_demo;

-- Users Table
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Categories Table
CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT
);

-- Products Table
CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL,
    category_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

-- Orders Table
CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pending','Shipped','Delivered') DEFAULT 'Pending',
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- OrderItems Table
CREATE TABLE OrderItems (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- Part 2: Data Insertion

-- Users
INSERT INTO Users (name,email,password) VALUES
('Ali Ahmad','ali@example.com','pass123'),
('Sara Khalid','sara@example.com','pass123'),
('John Smith','john@example.com','pass123'),
('Noor Hassan','noor@example.com','pass123'),
('Omar Yaseen','omar@example.com','pass123');

-- Categories
INSERT INTO Categories (name, description) VALUES
('Electronics','Electronic gadgets and devices'),
('Clothing','Men and Women Clothing'),
('Books','Educational and leisure books');

-- Products 
INSERT INTO Products (name,description,price,stock,category_id) VALUES
('Smartphone','Latest Android phone',300,50,1),
('Laptop','15-inch laptop',800,20,1),
('Headphones','Noise cancelling',100,30,1),
('T-Shirt','Cotton T-shirt',20,100,2),
('Jeans','Blue denim jeans',40,60,2),
('Jacket','Winter jacket',70,40,2),
('Novel','Best-selling novel',15,80,3),
('Textbook','University textbook',60,25,3),
('E-Reader','Portable e-book reader',120,15,1),
('Shoes','Running shoes',50,70,2);

-- Orders
INSERT INTO Orders (user_id,status) VALUES
(1,'Pending'),
(2,'Pending'),
(3,'Shipped');

-- OrderItems 
INSERT INTO OrderItems (order_id,product_id,quantity,price) VALUES
(1,1,1,300),  
(1,4,2,20),   
(1,7,1,15),   

(2,2,1,800),  
(2,5,2,40),   
(2,8,1,60),   

(3,3,1,100), 
(3,6,1,70),   
(3,10,2,50);  

-- Part 3: Basic Queries

-- 1. Show all products
SELECT name, price, stock FROM Products;

-- 2. Retrieve all orders 
SELECT * FROM Orders WHERE user_id=1;

-- 3. List all products 
SELECT * FROM Products WHERE category_id=2;

-- Part 4: Intermediate Queries

-- 1. Show each order with the user’s name and total amount spent
SELECT o.order_id, u.name, SUM(oi.quantity * oi.price) AS total_spent
FROM Orders o
JOIN Users u ON o.user_id = u.user_id
JOIN OrderItems oi ON o.order_id = oi.order_id
GROUP BY o.order_id, u.name;

-- 2. Find the top-selling product 
SELECT p.name, SUM(oi.quantity) AS total_sold
FROM OrderItems oi
JOIN Products p ON oi.product_id = p.product_id
GROUP BY p.name
ORDER BY total_sold DESC
LIMIT 1;

-- 3. Display the number 
SELECT u.name, COUNT(o.order_id) AS total_orders
FROM Users u
LEFT JOIN Orders o ON u.user_id = o.user_id
GROUP BY u.user_id;

-- 4. Show all order details
SELECT o.order_id, GROUP_CONCAT(p.name) AS products,
       SUM(oi.quantity) AS total_items,
       SUM(oi.quantity * oi.price) AS total_price
FROM Orders o
JOIN OrderItems oi ON o.order_id = oi.order_id
JOIN Products p ON oi.product_id = p.product_id
GROUP BY o.order_id;

-- Part 5: Updates and Deletions

-- 1. Update
UPDATE Products SET stock = stock - 1 WHERE product_id=1;

-- 2. Change the status 
UPDATE Orders SET status='Shipped' WHERE order_id=1;

-- 3. Delete 
DELETE FROM Products WHERE product_id=9;

-- Part 6: Advanced Challenges

-- 1. Create a VIEW that shows full order details
CREATE VIEW OrderDetailsView AS
SELECT o.order_id, u.name AS user_name,
       GROUP_CONCAT(p.name) AS product_names,
       SUM(oi.quantity * oi.price) AS total_price
FROM Orders o
JOIN Users u ON o.user_id = u.user_id
JOIN OrderItems oi ON o.order_id = oi.order_id
JOIN Products p ON oi.product_id = p.product_id
GROUP BY o.order_id, u.name;

-- 2. Stored Procedure
DELIMITER //
CREATE PROCEDURE CreateOrder(
    IN p_user_id INT,
    IN p_product_id INT,
    IN p_quantity INT
)
BEGIN
    DECLARE product_price DECIMAL(10,2);
    DECLARE new_order_id INT;

    -- Get product price
    SELECT price INTO product_price FROM Products WHERE product_id = p_product_id;

    -- Create new order
    INSERT INTO Orders (user_id,status) VALUES (p_user_id,'Pending');
    SET new_order_id = LAST_INSERT_ID();

    -- Insert order item
    INSERT INTO OrderItems (order_id,product_id,quantity,price)
    VALUES (new_order_id,p_product_id,p_quantity,product_price);

    -- Update stock
    UPDATE Products SET stock = stock - p_quantity WHERE product_id = p_product_id;
END //
DELIMITER ;

-- 3. Trigger
DELIMITER //
CREATE TRIGGER check_stock_before_insert
BEFORE INSERT ON OrderItems
FOR EACH ROW
BEGIN
    DECLARE current_stock INT;
    SELECT stock INTO current_stock FROM Products WHERE product_id = NEW.product_id;
    IF NEW.quantity > current_stock THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Not enough stock available';
    END IF;
END //
DELIMITER ;
