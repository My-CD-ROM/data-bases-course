----------- TASK 1 -----------

CREATE OR REPLACE FUNCTION price_with_discount(price REAL, discount INTEGER)
RETURNS REAL AS $$
BEGIN
	RETURN price - (price * discount / 100);
END;
$$ LANGUAGE plpgsql

SELECT name, price, price_with_discount(price, 25) FROM products

----------- TASK 2 -----------

CREATE OR REPLACE FUNCTION price_category(price REAL)
RETURNS TEXT AS $$
BEGIN
	IF price IS NULL THEN
	  RETURN 'неможливо визначити';
	ELSIF price < 100 THEN
		RETURN 'дешевий товар';
	ELSIF price < 1000 THEN
		RETURN 'недорогий товар';
	ELSE
		RETURN 'дорогий товар';
	END IF;
END;
$$ LANGUAGE plpgsql

SELECT name, price, price_category(price), stock_quantity
FROM products

----------- TASK 3 -----------

CREATE OR REPLACE FUNCTION filter_by_quantity_to_biggest(p_quantity INTEGER)
RETURNS TABLE (id INTEGER, name TEXT, price REAL, stock_quantity INTEGER) AS $$
BEGIN
	RETURN QUERY
	SELECT p.id, p.name, p.price, p.stock_quantity FROM products p WHERE p.stock_quantity > p_quantity;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM filter_by_quantity_to_biggest(50);

SELECT id, name, price, stock_quantity FROM products WHERE stock_quantity > 50;

----------- TASK 4 -----------

CREATE OR REPLACE FUNCTION filter_by_price_to_biggest(p_price REAL)
RETURNS TABLE (id INTEGER, name TEXT, price REAL, stock_quantity INTEGER) AS $$
BEGIN
	RETURN QUERY
	SELECT p.id, p.name, p.price, p.stock_quantity FROM products p WHERE p.price > p_price;
	COMMIT;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM filter_by_price_to_biggest(500);

-- ERROR:  неприпустиме завершення транзакції
-- CONTEXT:  Функція PL/pgSQL filter_by_price_to_biggest(real) рядок 5 в COMMIT

-- Функції заборонено заверувати транзакцію, тому що вона її не починає, а отже це частина чужої транзакції

----------- TASK 5 -----------

SELECT id, name, price, stock_quantity, price_category(price)
FROM products
WHERE price_category(price) = 'дорогий товар'

----------- TASK 6 -----------

CREATE OR REPLACE FUNCTION count_by_category_in_products()
RETURNS TABLE(category TEXT, products_in_category INTEGER) AS $$
BEGIN
	RETURN QUERY
	SELECT p.category, COUNT(*) FROM products p GROUP BY p.category;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM count_by_category_in_products()

-- ERROR:  structure of query does not match function result type
-- Повернений тип bigint не відповідає очікуваному типу integer у стовпці "products_in_category" (позиція 2). 

CREATE OR REPLACE FUNCTION count_by_category_in_products()
RETURNS TABLE(category TEXT, products_in_category INTEGER) AS $$
BEGIN
	RETURN QUERY
	SELECT p.category, COUNT(*)::INTEGER FROM products p GROUP BY p.category;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM count_by_category_in_products()

DROP FUNCTION count_by_category_in_products()

CREATE OR REPLACE FUNCTION count_by_category_in_products()
RETURNS TABLE(category TEXT, products_in_category BIGINT) AS $$
BEGIN
	RETURN QUERY
	SELECT p.category, COUNT(*) FROM products p GROUP BY p.category;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM count_by_category_in_products()