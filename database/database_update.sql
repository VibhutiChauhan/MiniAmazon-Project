-- =============================================
--  MiniAmazon — DATABASE UPDATE
--  Run this in phpMyAdmin > miniamazon DB > SQL tab
--  Ya paste karo ane Go button daabo
-- =============================================

USE miniamazon;

-- ─── STEP 1: orders table ma payment_method column add karo ───
ALTER TABLE orders
  ADD COLUMN IF NOT EXISTS payment_method VARCHAR(50) DEFAULT 'cod';

-- ─── STEP 2: order_items table ma discount ane subtotal add karo ───
ALTER TABLE order_items
  ADD COLUMN IF NOT EXISTS discount DECIMAL(5,2) DEFAULT 0,
  ADD COLUMN IF NOT EXISTS subtotal DECIMAL(10,2) DEFAULT 0;

-- ─── STEP 3: Check karo ke badha tables sari rite baneli che ───
SHOW TABLES;

-- ─── STEP 4: Categories data (jathu hoy to aa run karo) ───
INSERT IGNORE INTO categories (name) VALUES
  ('Electronics'),
  ('Fashion'),
  ('Home & Living'),
  ('Beauty'),
  ('Sports'),
  ('Books'),
  ('Toys & Kids'),
  ('Grocery');

-- ─── Done! Hu run karo ane page refresh karo ───