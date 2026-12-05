----------- TASK 1 -----------

CREATE PROCEDURE add_order(p_product_id INTEGER, p_customer_id INTEGER, p_quantity INTEGER, p_status TEXT)
LANGUAGE plpgsql
AS $$
DECLARE
	v_stock INTEGER;
BEGIN
	IF p_quantity IS NULL OR p_quantity <= 0 THEN
		RAISE EXCEPTION 'Кількість повинна бути додатньою(введено %)', p_quantity;
	END IF;

	IF p_status IS NULL OR TRIM(p_status) = '' THEN
		RAISE EXCEPTION 'Статус не може бути пустим';
	END IF;

	SELECT stock_quantity INTO v_stock FROM products WHERE id = p_product_id;

	IF NOT FOUND THEN
		RAISE EXCEPTION 'Товар з id % не існує', p_product_id;
	END IF;

	IF v_stock < p_quantity THEN
		RAISE EXCEPTION 'Недостатньо товарів на складі. Є % шт. товару, а введено %', v_stock, p_quantity;
	END IF;

	INSERT INTO orders (product_id, customer_id, order_date, quantity, status) VALUES (p_product_id, p_customer_id, CURRENT_DATE, p_quantity, p_status);
	UPDATE products SET stock_quantity = v_stock - p_quantity WHERE id = p_product_id;
	RAISE NOTICE 'Замовлення успішно додано. Залишається % шт. товару з id %', v_stock - p_quantity, p_product_id;
END;
$$;

CALL add_order(15, 6, 1, 'замовлено');

CALL add_order(5, 1, 11, 'замовлено');

-- ERROR:  Недостатньо товарів на складі. Є 8 шт. товару, а введено 11
-- CONTEXT:  Функція PL/pgSQL add_order(integer,integer,integer,text) рядок 20 в RAISE 

SELECT * FROM orders; -- Без змін

CALL add_order(16, 4, 1, '');

-- ERROR:  Статус не може бути пустим
-- CONTEXT:  Функція PL/pgSQL add_order(integer,integer,integer,text) рядок 10 в RAISE 

SELECT * FROM orders; -- Без змін

----------- TASK 2 -----------

CALL add_order(22, 44, 1, 'замовлено');

-- ERROR:  insert або update в таблиці "orders" порушує обмеження зовнішнього ключа "orders_customer_id_fkey"
-- Ключ (customer_id)=(44) не присутній в таблиці "customers". 

CREATE OR REPLACE PROCEDURE add_order(p_product_id INTEGER, p_customer_id INTEGER, p_quantity INTEGER, p_status TEXT)
LANGUAGE plpgsql
AS $$
DECLARE
	v_stock INTEGER;
BEGIN
	IF p_quantity IS NULL OR p_quantity <= 0 THEN
		RAISE EXCEPTION 'Кількість повинна бути додатньою(введено %)', p_quantity;
	END IF;

	IF p_status IS NULL OR TRIM(p_status) = '' THEN
		RAISE EXCEPTION 'Статус не може бути пустим';
	END IF;

	SELECT stock_quantity INTO v_stock FROM products WHERE id = p_product_id;

	IF NOT FOUND THEN
		RAISE EXCEPTION 'Товар з id % не існує', p_product_id;
	END IF;

	IF v_stock < p_quantity THEN
		RAISE EXCEPTION 'Недостатньо товарів на складі. Є % шт. товару, а введено %', v_stock, p_quantity;
	END IF;

	INSERT INTO orders (product_id, customer_id, order_date, quantity, status) VALUES (p_product_id, p_customer_id, CURRENT_DATE, p_quantity, p_status);
	UPDATE products SET stock_quantity = v_stock - p_quantity WHERE id = p_product_id;
	RAISE NOTICE 'Замовлення успішно додано. Залишається % шт. товару з id %', v_stock - p_quantity, p_product_id;
EXCEPTION
	WHEN foreign_key_violation THEN
		RAISE EXCEPTION 'Клієнта з id % не існує', p_customer_id;
END;
$$;

CALL add_order(22, 44, 1, 'замовлено');

-- ERROR:  Клієнта з id 44 не існує
-- CONTEXT:  Функція PL/pgSQL add_order(integer,integer,integer,text) рядок 27 в RAISE 

SELECT * FROM orders; -- Так і залишилось 18 клієнтів

----------- TASK 3 -----------

CREATE PROCEDURE raise_the_price (p_raise_percent NUMERIC, p_max_price NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
	v_record RECORD;
	v_new_price NUMERIC;
BEGIN
	FOR v_record IN SELECT id, name, price FROM products ORDER BY id LOOP
		v_new_price := round(v_record.price::NUMERIC * (100 + p_raise_percent) / 100, 2);

		IF v_new_price > p_max_price THEN
			RAISE EXCEPTION 'Ціна товару з id % перевищила б межу: %', v_record.id, p_max_price;
		END IF;

		UPDATE products SET price = v_new_price WHERE id = v_record.id;
		COMMIT;
	END LOOP;
END;
$$;

SELECT * FROM products;

CALL raise_the_price(20, 2000);

SELECT * FROM products;

----------- TASK 4 -----------

BEGIN;
CALL raise_the_price(20, 1000000);

-- ERROR:  неприпустиме завершення транзакції
-- CONTEXT:  Функція PL/pgSQL raise_the_price(numeric,numeric) рядок 14 в COMMIT 

ROLLBACK;

SELECT * FROM products; -- Значення справді не змінились

CREATE OR REPLACE PROCEDURE add_order(p_product_id INTEGER, p_customer_id INTEGER, p_quantity INTEGER, p_status TEXT)
LANGUAGE plpgsql
AS $$
DECLARE
	v_stock INTEGER;
BEGIN
	IF p_quantity IS NULL OR p_quantity <= 0 THEN
		RAISE EXCEPTION 'Кількість повинна бути додатньою(введено %)', p_quantity;
	END IF;

	IF p_status IS NULL OR TRIM(p_status) = '' THEN
		RAISE EXCEPTION 'Статус не може бути пустим';
	END IF;

	SELECT stock_quantity INTO v_stock FROM products WHERE id = p_product_id;

	IF NOT FOUND THEN
		RAISE EXCEPTION 'Товар з id % не існує', p_product_id;
	END IF;

	IF v_stock < p_quantity THEN
		RAISE EXCEPTION 'Недостатньо товарів на складі. Є % шт. товару, а введено %', v_stock, p_quantity;
	END IF;

	INSERT INTO orders (product_id, customer_id, order_date, quantity, status) VALUES (p_product_id, p_customer_id, CURRENT_DATE, p_quantity, p_status);
	UPDATE products SET stock_quantity = v_stock - p_quantity WHERE id = p_product_id;
	RAISE NOTICE 'Замовлення успішно додано. Залишається % шт. товару з id %', v_stock - p_quantity, p_product_id;
	COMMIT;
EXCEPTION
	WHEN foreign_key_violation THEN
		RAISE EXCEPTION 'Клієнта з id % не існує', p_customer_id;
END;
$$;

CALL add_order(26, 3, 1, 'замовлено');

-- ERROR:  неможливо затвердити, коли підтранзакції активні
-- CONTEXT:  Функція PL/pgSQL add_order(integer,integer,integer,text) рядок 26 в COMMIT 

CREATE OR REPLACE PROCEDURE add_order(p_product_id INTEGER, p_customer_id INTEGER, p_quantity INTEGER, p_status TEXT)
LANGUAGE plpgsql
AS $$
DECLARE
	v_stock INTEGER;
BEGIN
	IF p_quantity IS NULL OR p_quantity <= 0 THEN
		RAISE EXCEPTION 'Кількість повинна бути додатньою(введено %)', p_quantity;
	END IF;

	IF p_status IS NULL OR TRIM(p_status) = '' THEN
		RAISE EXCEPTION 'Статус не може бути пустим';
	END IF;

	SELECT stock_quantity INTO v_stock FROM products WHERE id = p_product_id;

	IF NOT FOUND THEN
		RAISE EXCEPTION 'Товар з id % не існує', p_product_id;
	END IF;

	IF v_stock < p_quantity THEN
		RAISE EXCEPTION 'Недостатньо товарів на складі. Є % шт. товару, а введено %', v_stock, p_quantity;
	END IF;

	INSERT INTO orders (product_id, customer_id, order_date, quantity, status) VALUES (p_product_id, p_customer_id, CURRENT_DATE, p_quantity, p_status);
	UPDATE products SET stock_quantity = v_stock - p_quantity WHERE id = p_product_id;
	RAISE NOTICE 'Замовлення успішно додано. Залишається % шт. товару з id %', v_stock - p_quantity, p_product_id;
EXCEPTION
	WHEN foreign_key_violation THEN
		RAISE EXCEPTION 'Клієнта з id % не існує', p_customer_id;
END;
$$;

----------- TASK 5 -----------

CREATE OR REPLACE PROCEDURE raise_the_price (p_raise_percent NUMERIC, p_max_price NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
	v_record RECORD;
	v_new_price NUMERIC;
BEGIN
	FOR v_record IN SELECT id, name, price FROM products ORDER BY id LOOP
		v_new_price := round(v_record.price::NUMERIC * (100 + p_raise_percent) / 100, 2);

		IF v_new_price > p_max_price THEN
			RAISE EXCEPTION 'Ціна товару з id % перевищила б межу: %', v_record.id, p_max_price;
		END IF;

		UPDATE products SET price = v_new_price WHERE id = v_record.id;
	END LOOP;
END;
$$;

UPDATE products SET price = 500.45 WHERE id = 1;
UPDATE products SET price = 1234.12 WHERE id = 2;
UPDATE products SET price = 584.56 WHERE id = 3;
UPDATE products SET price = 679.1 WHERE id = 4;

SELECT * FROM products;

CALL raise_the_price(20, 2000);

SELECT * FROM products;