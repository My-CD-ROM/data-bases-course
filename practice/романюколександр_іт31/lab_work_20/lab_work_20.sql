----------- TASK 1 -----------

CREATE VIEW products_with_s_size AS
SELECT id, name, size, price, stock_quantity FROM products
WHERE size = 'S';

SELECT * FROM products_with_s_size;

----------- TASK 2 -----------

SELECT * FROM products_with_s_size;

INSERT INTO products (name, category, size, price, stock_quantity) VALUES
('Синя федора', 'аксесуари', 'S', 599.00, 20)

SELECT * FROM products_with_s_size;

----------- TASK 3 -----------

INSERT INTO products_with_s_size (name, size, price, stock_quantity) VALUES
('Рожевий шарф', 'S', 199.00, 67)

SELECT * FROM products;

----------- TASK 4 -----------

CREATE MATERIALIZED VIEW products_with_s_size_2 AS
SELECT id, name, size, price, stock_quantity 
FROM products
WHERE size = 'S';

INSERT INTO products (name, category, size, price, stock_quantity) VALUES
('Сині порвані джинси', 'штани', 'S', 1999.99, 43);

SELECT COUNT(*) FROM products_with_s_size; -- 7

SELECT COUNT(*) FROM products_with_s_size_2; -- 6

REFRESH MATERIALIZED VIEW products_with_s_size_2

SELECT COUNT(*) FROM products_with_s_size_2; -- 7

----------- TASK 5 -----------

CREATE OR REPLACE VIEW products_with_s_size AS
SELECT id, name, size, price, stock_quantity, category 
FROM products
WHERE size = 'S'

SELECT * FROM products_with_s_size

----------- TASK 6 -----------

CREATE VIEW orders_view AS
SELECT products.name AS "product name", customers.first_name, customers.last_name, quantity, order_date, status
FROM orders
JOIN products ON products.id = orders.product_id
JOIN customers ON customers.id = orders.customer_id

INSERT INTO orders_view (quantity, order_date, status) VALUES
(1, '2026-11-25', 'відправлено')

CREATE OR REPLACE VIEW products_with_s_size AS
SELECT id, name, size, price, stock_quantity, category 
FROM products
WHERE size = 'S'
WITH CHECK OPTION

INSERT INTO products_with_s_size (name, category, size, price, stock_quantity) VALUES
('Рожевий халат з різнокольоровими метеликами', 'халати', 'S', 239.99, 53);

INSERT INTO products_with_s_size (name, category, size, price, stock_quantity) VALUES
('Рожевий халат з різнокольоровими метеликами', 'халати', 'X', 239.99, 53);