-- CREATE DATABASE
DROP DATABASE IF EXISTS restaurant_system;
CREATE DATABASE IF NOT EXISTS restaurant_system;
USE restaurant_system;

-- USERS (ADMIN & STAFF LOGIN)
CREATE TABLE users(
	 user_id INT AUTO_INCREMENT PRIMARY KEY,
     username VARCHAR(50) UNIQUE NOT NULL,
     password VARCHAR(255) NOT NULL,
     role ENUM('Admin', 'Staff') NOT NULL,
     created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- STAFF DETAILS
CREATE TABLE Staff(
	  staff_id INT AUTO_INCREMENT PRIMARY KEY,
      user_id INT,
      name VARCHAR(100),
      phone VARCHAR(15),
      position VARCHAR(50),
      FOREIGN KEY(user_id) REFERENCES users(user_id)
);

-- RESTAURANT TABLES
CREATE TABLE restaurant_tables(
	 table_id INT AUTO_INCREMENT PRIMARY KEY,
     table_number INT UNIQUE NOT NULL,
     capacity INT,
     status ENUM('Available', 'Occupied', 'Reserved') DEFAULT 'Available'
);

-- MENU CATEGORIES
CREATE TABLE menu_categories(
	 category_id INT AUTO_INCREMENT PRIMARY KEY,
     category_name VARCHAR(100) UNIQUE NOT NULL
);

-- MENU ITEMS
CREATE TABLE menu_items(
	 item_id INT AUTO_INCREMENT PRIMARY KEY,
     category_id INT,
     item_name VARCHAR(100) NOT NULL,
     price DECIMAL(10, 2) NOT NULL,
     availability BOOLEAN DEFAULT TRUE,
     FOREIGN KEY (category_id) REFERENCES menu_categories(category_id)
);

-- BILLS TABLE
CREATE TABLE bills(
	 bill_id INT AUTO_INCREMENT PRIMARY KEY,
     table_id INT,
     customer_name VARCHAR(100),
     bill_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
     status ENUM('Open', 'Paid') DEFAULT 'Open',
     FOREIGN KEY(table_id) REFERENCES restaurant_tables(table_id)
);

-- ORDERS TABLE
CREATE TABLE orders(
	 order_id INT AUTO_INCREMENT PRIMARY KEY,
     bill_id INT NOT NULL,
     order_type ENUM('Dine-In', 'Takeaway'),
     staff_id INT,
     order_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
     status ENUM('Pending', 'Preparing', 'Served', 'Completed') DEFAULT 'Pending',
     
     FOREIGN KEY(bill_id) REFERENCES bills(bill_id),
     FOREIGN KEY(staff_id) REFERENCES staff(staff_id)
);

-- ORDER ITEMS
CREATE TABLE order_items(
	 order_item_id INT AUTO_INCREMENT PRIMARY KEY,
     order_id INT NOT NULL,
     item_id INT NOT NULL,
     quantity INT NOT NULL,
     price DECIMAL(10, 2) NOT NULL,
     
     FOREIGN KEY(order_id) REFERENCES orders(order_id),
     FOREIGN KEY(item_id) REFERENCES menu_items(item_id)
);

-- PAYMENTS TABLE
CREATE TABLE payments(
	 payment_id INT AUTO_INCREMENT PRIMARY KEY,
     bill_id INT NOT NULL,
     amount DECIMAL(10, 2),
     payment_method ENUM('Cash', 'Card', 'UPI'),
     payment_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
     
     FOREIGN KEY(bill_id) REFERENCES bills(bill_id)
);

SELECT
b.bill_id,
CASE
     WHEN o.order_type = 'Takeaway' THEN b.customer_name
     ELSE CONCAT('Table', rt.table_number)
END AS bill_for,
o.order_type,
mi.item_name,
oi.quantity,
oi.price,
(oi.quantity * oi.price) AS total
FROM bills b
LEFT JOIN restaurant_tables rt ON b.table_id = rt.table_id
JOIN orders o ON b.bill_id = o.bill_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN menu_items mi ON oi.item_id = mi.item_id
WHERE b.bill_id = 1;