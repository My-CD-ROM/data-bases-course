----------- TASK 1 -----------

CREATE TABLE products_log (
	id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	product_id INTEGER,
	action TEXT,
	old_quantity INTEGER,
	new_quantity INTEGER,
	logged_at TIMESTAMP DEFAULT now()
);

----------- TASK 2 -----------

CREATE FUNCTION log_quantity_change() RETURNS TRIGGER AS $$
BEGIN
	IF TG_OP = 'INSERT' THEN
		INSERT INTO products_log(product_id, action, old_quantity, new_quantity) 
		VALUES (NEW.id, 'INSERT', NULL, NEW.stock_quantity);
	ELSIF TG_OP = 'UPDATE' THEN
		INSERT INTO products_log(product_id, action, old_quantity, new_quantity) 
		VALUES (NEW.id, 'UPDATE', OLD.stock_quantity, NEW.stock_quantity);
	END IF;
	RETURN NEW;
END;
$$ LANGUAGE plpgsql

CREATE TRIGGER trg_products_quantity
AFTER INSERT OR UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION log_quantity_change()

INSERT INTO products (name, category, size, price, stock_quantity) VALUES
('Шапка-пакет', 'аксесуари', 'X',  999.99, 8)

UPDATE products SET stock_quantity = stock_quantity + 50 WHERE id = 18

SELECT * FROM products_log -- у першому old_quantity NULL, а new_quantity - 8; у другому old_quantity 64, а new_quantity - 114

----------- TASK 3 -----------

CREATE FUNCTION prevent_negative_price() RETURNS TRIGGER AS $$
BEGIN
	IF NEW.price < 0 THEN
		RAISE EXCEPTION 'Ціна не може бути від''ємною';
	END IF;
	RETURN NEW;
END;
$$ LANGUAGE plpgsql

CREATE TRIGGER trg_check_price
BEFORE INSERT OR UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION prevent_negative_price()

----------- TASK 4 -----------

UPDATE products SET price = -564 WHERE id = 20

SELECT * FROM products WHERE id = 20 -- Ціна не змінилась

----------- TASK 5 -----------

UPDATE products SET price = 99, stock_quantity = stock_quantity + 3 WHERE id = 11

SELECT products.id, products.name, products.price, products.stock_quantity, products_log.old_quantity, products_log.action FROM products
INNER JOIN products_log ON products.id = products_log.product_id
WHERE products.id = 11 -- Зміна відобразилась, а ціна стала 99

UPDATE products SET price = -199, stock_quantity = stock_quantity + 111 WHERE id = 16

SELECT products.id, products.name, products.price, products.stock_quantity, products_log.old_quantity, products_log.action FROM products
LEFT JOIN products_log ON products.id = products_log.product_id
WHERE products.id = 16 -- Рядок в products не змінився, а в products_log новий рядок не додався