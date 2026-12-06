-- Практика 22. Процедури у PostgreSQL
-- Варіант 2, інтернет-магазин одягу. База: clothing_store_db (стан після практики 21)
-- Атомарна пара з практики 14: INSERT у orders + UPDATE залишку в products.
-- Виконувати у Query Tool частинами; команди з поміткою "Виконати окремо" дають помилку.
-- Номери id у вашій базі можуть відрізнятися від записаних у коментарях.

-- Завдання 1. Процедура для атомарної пари: нове замовлення + зменшення залишку
CREATE PROCEDURE register_order(p_product_id INTEGER, p_client_id INTEGER, p_quantity INTEGER)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO orders (product_id, client_id, order_date, quantity)
    VALUES (p_product_id, p_client_id, CURRENT_DATE, p_quantity);

    UPDATE products SET stock_quantity = stock_quantity - p_quantity WHERE id = p_product_id;
END;
$$;

SELECT id, name, stock_quantity FROM products WHERE id = 1;
-- Стан ДО: (1, Футболка базова, 40)
SELECT COUNT(*) AS orders_count, MAX(id) AS max_id FROM orders;
-- ДО: 11 замовлень, max id = 11

CALL register_order(1, 1, 2);
-- CALL

SELECT id, name, stock_quantity FROM products WHERE id = 1;
-- Стан ПІСЛЯ: (1, Футболка базова, 38), залишок зменшився на 2
SELECT * FROM orders WHERE id = (SELECT MAX(id) FROM orders);
-- Результат: id 13 | product_id 1 | client_id 1 | order_date (сьогодні) | quantity 2
SELECT COUNT(*) AS orders_count, MAX(id) AS max_id FROM orders;
-- ПІСЛЯ: 12 замовлень, max id = 13
-- (id пропустив 12: невдалий INSERT з практики 19 теж витратив номер лічильника,
-- у вашій базі номери можуть відрізнятися, це нормально)


-- Завдання 2. Свідомі помилки виклику
-- Виконати окремо
SELECT register_order(1, 1, 2);
-- ERROR:  register_order(integer, integer, integer) is a procedure
-- LINE 1: SELECT register_order(1, 1, 2);
--                ^
-- HINT:  To call a procedure, use CALL.

-- Виконати окремо
CALL register_order(1, 1);
-- ERROR:  procedure register_order(integer, integer) does not exist
-- LINE 1: CALL register_order(1, 1);
--              ^
-- HINT:  No procedure matches the given name and argument types. You might need to add explicit type casts.


-- Завдання 3. Перевірка вхідних даних
CREATE OR REPLACE PROCEDURE register_order(p_product_id INTEGER, p_client_id INTEGER, p_quantity INTEGER)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE EXCEPTION 'Кількість у замовленні має бути більшою за нуль (отримано %, товар %)', p_quantity, p_product_id;
    END IF;

    INSERT INTO orders (product_id, client_id, order_date, quantity)
    VALUES (p_product_id, p_client_id, CURRENT_DATE, p_quantity);

    UPDATE products SET stock_quantity = stock_quantity - p_quantity WHERE id = p_product_id;
END;
$$;

SELECT id, stock_quantity FROM products WHERE id = 2;
-- ДО: (2, 15)
SELECT COUNT(*) FROM orders;
-- ДО: 12

CALL register_order(2, 2, 1);
-- CALL (успіх)

SELECT id, stock_quantity FROM products WHERE id = 2;
-- Після успішного виклику: (2, 14)
SELECT COUNT(*) FROM orders;
-- Після успішного виклику: 13

-- Виконати окремо
CALL register_order(2, 2, -3);
-- ERROR:  Кількість у замовленні має бути більшою за нуль (отримано -3, товар 2)
-- CONTEXT:  PL/pgSQL function register_order(integer,integer,integer) line 4 at RAISE

SELECT id, stock_quantity FROM products WHERE id = 2;
-- Після помилки: (2, 14), без змін
SELECT COUNT(*) FROM orders;
-- Після помилки: 13, без змін


-- Завдання 4. OUT-параметр
CREATE PROCEDURE register_order_ret(
    p_product_id INTEGER,
    p_client_id INTEGER,
    p_quantity INTEGER,
    OUT p_order_id INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE EXCEPTION 'Кількість у замовленні має бути більшою за нуль (отримано %, товар %)', p_quantity, p_product_id;
    END IF;

    INSERT INTO orders (product_id, client_id, order_date, quantity)
    VALUES (p_product_id, p_client_id, CURRENT_DATE, p_quantity)
    RETURNING id INTO p_order_id;

    UPDATE products SET stock_quantity = stock_quantity - p_quantity WHERE id = p_product_id;
END;
$$;

CALL register_order_ret(4, 2, 1, NULL);
-- p_order_id = 15 (нове замовлення)

SELECT MAX(id) FROM orders;
-- Результат: 15, збігається з p_order_id

SELECT p.proname, pg_get_function_arguments(p.oid) AS args, p.prokind
FROM pg_proc p
WHERE p.proname IN ('register_order', 'register_order_ret')
ORDER BY p.proname;
-- register_order     | IN p_product_id integer, IN p_client_id integer, IN p_quantity integer
-- register_order_ret | IN p_product_id integer, IN p_client_id integer, IN p_quantity integer, OUT p_order_id integer
-- prokind = p (процедура) для обох. У psql: \df, у pgAdmin: Schemas > public > Procedures
