-- =============================================
--  MiniAmazon — MySQL Database Schema
--  Run this file once in phpMyAdmin or MySQL CLI
--  Command: mysql -u root -p < miniamazon.sql
-- =============================================

CREATE DATABASE IF NOT EXISTS miniamazon
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE miniamazon;

-- ─── USERS ───────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
    id            INT          AUTO_INCREMENT PRIMARY KEY,
    first_name    VARCHAR(80)  NOT NULL,
    last_name     VARCHAR(80)  NOT NULL,
    username      VARCHAR(80)  NOT NULL UNIQUE,
    email         VARCHAR(120) NOT NULL UNIQUE,
    password      VARCHAR(255) NOT NULL,
    created_at    DATETIME     DEFAULT CURRENT_TIMESTAMP
);

-- ─── CATEGORIES ──────────────────────────────
CREATE TABLE IF NOT EXISTS categories (
    id    INT         AUTO_INCREMENT PRIMARY KEY,
    name  VARCHAR(80) NOT NULL UNIQUE
);

-- ─── SUBCATEGORIES ───────────────────────────
CREATE TABLE IF NOT EXISTS subcategories (
    id          INT         AUTO_INCREMENT PRIMARY KEY,
    subcat_name VARCHAR(80) NOT NULL,
    category_id INT         NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);

-- ─── PRODUCTS ────────────────────────────────
CREATE TABLE IF NOT EXISTS products (
    id          INT            AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(200)   NOT NULL,
    category    INT,
    subcategory INT,
    price       DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
    discount    INT            DEFAULT 0,
    description TEXT,
    image_url   VARCHAR(300),
    created_at  DATETIME       DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category)    REFERENCES categories(id)    ON DELETE SET NULL,
    FOREIGN KEY (subcategory) REFERENCES subcategories(id) ON DELETE SET NULL
);

-- ─── ORDERS ──────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
    id               INT           AUTO_INCREMENT PRIMARY KEY,
    user_id          INT           NOT NULL,
    total_amount     DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    status           ENUM('Pending','Processing','Shipped','Delivered','Cancelled') DEFAULT 'Pending',
    shipping_address TEXT,
    order_date       DATETIME      DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ─── ORDER ITEMS ─────────────────────────────
CREATE TABLE IF NOT EXISTS order_items (
    id         INT           AUTO_INCREMENT PRIMARY KEY,
    order_id   INT           NOT NULL,
    product_id INT           NOT NULL,
    quantity   INT           NOT NULL DEFAULT 1,
    price      DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id)   REFERENCES orders(id)   ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- ─── CART ITEMS ──────────────────────────────
CREATE TABLE IF NOT EXISTS cart_items (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    product_id INT NOT NULL,
    quantity   INT NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- ─── ADMIN USERS ─────────────────────────────
CREATE TABLE IF NOT EXISTS admin_users (
    id         INT          AUTO_INCREMENT PRIMARY KEY,
    username   VARCHAR(80)  NOT NULL UNIQUE,
    password   VARCHAR(255) NOT NULL,
    created_at DATETIME     DEFAULT CURRENT_TIMESTAMP
);

-- ─── DEFAULT ADMIN (password: admin123) ──────
INSERT IGNORE INTO admin_users (username, password)
VALUES ('admin', '$2b$12$KIXQv5v5v5v5v5v5v5v5vOQv5v5v5v5v5v5v5v5v5v5v5v5v5v5v5');

-- NOTE: After setup, go to /admin/login and change password
-- Or run this in Python to generate correct hash:
--   from werkzeug.security import generate_password_hash
--   print(generate_password_hash("admin123"))
-- Then UPDATE admin_users SET password='<hash>' WHERE username='admin';