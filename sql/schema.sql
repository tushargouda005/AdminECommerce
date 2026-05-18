USE ecommerce_admin;

-- Add category and image_url to products
ALTER TABLE products ADD COLUMN IF NOT EXISTS category VARCHAR(50) DEFAULT 'General';
ALTER TABLE products ADD COLUMN IF NOT EXISTS image_url VARCHAR(255) DEFAULT '';

-- Activity log table
CREATE TABLE IF NOT EXISTS activity_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50),
    action VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Update sample products
UPDATE products SET category='Electronics', image_url='https://via.placeholder.com/60' WHERE id=1;
UPDATE products SET category='Accessories', image_url='https://via.placeholder.com/60' WHERE id=2;
UPDATE products SET category='Accessories', image_url='https://via.placeholder.com/60' WHERE id=3;