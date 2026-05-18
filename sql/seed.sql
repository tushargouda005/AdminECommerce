USE ecommerce_admin;

INSERT INTO users (username, password, role) VALUES
('admin', 'admin123', 'admin'),
('staff1', 'staff123', 'staff');

INSERT INTO products (name, description, price, stock) VALUES
('Laptop', '15 inch laptop', 55000.00, 10),
('Mouse', 'Wireless mouse', 499.00, 50),
('Keyboard', 'Mechanical keyboard', 1999.00, 30);

INSERT INTO orders (customer_name, total_amount, status) VALUES
('Rahul Sharma', 55499.00, 'pending'),
('Priya Nair', 2498.00, 'delivered');