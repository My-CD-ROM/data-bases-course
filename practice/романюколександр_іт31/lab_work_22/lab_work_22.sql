----------- TASK 1 -----------

CREATE PROCEDURE insert_order(p_product_id INTEGER, p_customer_id INTEGER, p_quantity INTEGER, p_status TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
	INSERT INTO orders (product_id, customer_id, order_date, quantity, status)
	VALUES (p_product_id, p_customer_id, CURRENT_DATE, p_quantity, p_status);

	UPDATE products SET stock_quantity = stock_quantity - p_quantity WHERE id = p_product_id;
END;
$$;

SELECT * FROM orders;

SELECT * FROM products WHERE id = 23;

CALL insert_order(23, 7, 1, 'замовлено')

SELECT * FROM orders;

SELECT * FROM products WHERE id = 23;

----------- TASK 2 -----------

SELECT insert_order(20, 6, 1, 'замовлено')

-- ERROR:  insert_order(integer, integer, integer, unknown) - процедура
-- LINE 1: SELECT insert_order(20, 6, 1, 'замовлено')
-- HINT:  Щоб викликати процедуру, використайте CALL.

CALL insert_order(20, 6)

-- ERROR:  процедура insert_order(integer, integer) не існує
-- LINE 1: CALL insert_order(20, 6)
-- HINT:  Процедуру з цим ім'ям і типами аргументів не знайдено. Можливо, вам слід додати явні приведення типів. 

----------- TASK 3 -----------

CREATE OR REPLACE PROCEDURE insert_order(p_product_id INTEGER, p_customer_id INTEGER, p_quantity INTEGER, p_status TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
	IF p_quantity < 1 OR p_quantity IS NULL THEN
		RAISE EXCEPTION 'Кількість не може бути нульовою чи нижчою за нуль (введено %)', p_quantity;
	END IF;
	
	INSERT INTO orders (product_id, customer_id, order_date, quantity, status)
	VALUES (p_product_id, p_customer_id, CURRENT_DATE, p_quantity, p_status);

	UPDATE products SET stock_quantity = stock_quantity - p_quantity WHERE id = p_product_id;
END;
$$;

CALL insert_order(20, 6, 1, 'замовлено') -- Без помилок, зміни відбулися

SELECT * FROM orders;

SELECT * FROM products WHERE id = 20;

CALL insert_order(16, 5, -1, 'замовлено') -- Зміни не відбулися

-- ERROR:  Кількість не може бути нульовою чи нижчою за нуль (введено -1)
-- CONTEXT:  Функція PL/pgSQL insert_order(integer,integer,integer,text) рядок 4 в RAISE 

SELECT * FROM orders;

SELECT * FROM products WHERE id = 20;

----------- TASK 4 -----------

CREATE PROCEDURE insert_order_ret(p_product_id INTEGER, p_customer_id INTEGER, p_quantity INTEGER, p_status TEXT, OUT p_added_order_id INTEGER)
LANGUAGE plpgsql
AS $$
BEGIN
	IF p_quantity < 1 OR p_quantity IS NULL THEN
		RAISE EXCEPTION 'Кількість не може бути нульовою чи нижчою за нуль (введено %)', p_quantity;
	END IF;
	
	INSERT INTO orders (product_id, customer_id, order_date, quantity, status)
	VALUES (p_product_id, p_customer_id, CURRENT_DATE, p_quantity, p_status)
	RETURNING id INTO p_added_order_id;

	UPDATE products SET stock_quantity = stock_quantity - p_quantity WHERE id = p_product_id;
END;
$$;

CALL insert_order_ret(17, 3, 1, 'замовлено', NULL); -- 20

SELECT MAX(id) FROM orders; -- 20

----------- TASK 5 -----------

