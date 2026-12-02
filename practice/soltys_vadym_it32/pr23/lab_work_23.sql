-- Практика 23. Транзакції та обробка помилок у процедурах PostgreSQL
-- Варіант 2, інтернет-магазин одягу. База: clothing_store_db (стан після практики 22)
-- Операція: замовлення (кількість > 0, товар існує, залишок >= кількості).
-- Порційне оновлення: products.price + N %, з межею.
-- Виконувати у Query Tool частинами. Блоки CREATE PROCEDURE виконувати цілком (до $$;).
-- Виклики з поміткою "Виконати окремо" виділяти й запускати окремо (F5).
-- Номери в лічильниках (кількість замовлень) у вашій базі можуть відрізнятися.
-- Для порівняння цін у завданнях 3-5 створюється допоміжна таблиця products_price_backup,
-- у кінці файлу вона видаляється.

-- Завдання 1. Процедура бізнес-операції з перевірками
CREATE PROCEDURE place_order(p_product_id INTEGER, p_client_id INTEGER, p_qty INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_stock INTEGER;
BEGIN
    IF p_qty IS NULL OR p_qty <= 0 THEN
        RAISE EXCEPTION 'Кількість має бути додатною, отримано %', p_qty;
    END IF;

    SELECT stock_quantity INTO v_stock FROM products WHERE id = p_product_id FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Товару з id % не існує', p_product_id;
    END IF;

    IF v_stock < p_qty THEN
        RAISE EXCEPTION 'Недостатньо на складі: є %, потрібно %', v_stock, p_qty;
    END IF;

    INSERT INTO orders (product_id, client_id, order_date, quantity)
    VALUES (p_product_id, p_client_id, CURRENT_DATE, p_qty);

    UPDATE products SET stock_quantity = stock_quantity - p_qty WHERE id = p_product_id;

    RAISE NOTICE 'Замовлено % шт., залишок %', p_qty, v_stock - p_qty;
END;
$$;

SELECT id, stock_quantity FROM products WHERE id = 5;
-- ДО: (5, 12)
SELECT COUNT(*) AS orders_cnt FROM orders;
-- ДО: 14 замовлень

CALL place_order(5, 1, 2);
-- NOTICE:  Замовлено 2 шт., залишок 10
-- CALL

SELECT id, stock_quantity FROM products WHERE id = 5;
-- ПІСЛЯ: (5, 10), залишок зменшився на 2
SELECT COUNT(*) AS orders_cnt FROM orders;
-- ПІСЛЯ: 15 замовлень, додалось одне

SELECT id, stock_quantity FROM products WHERE id = 3;
-- (3, 6)

CALL place_order(3, 1, 0);
-- ERROR:  Кількість має бути додатною, отримано 0
-- CONTEXT:  PL/pgSQL function place_order(integer,integer,integer) line 6 at RAISE
SELECT (SELECT COUNT(*) FROM orders) AS orders_cnt, (SELECT stock_quantity FROM products WHERE id = 3) AS stock_3;
-- Без змін: 15 замовлень, залишок товару 3 = 6

CALL place_order(99, 1, 1);
-- ERROR:  Товару з id 99 не існує
-- CONTEXT:  PL/pgSQL function place_order(integer,integer,integer) line 12 at RAISE
SELECT (SELECT COUNT(*) FROM orders) AS orders_cnt, (SELECT stock_quantity FROM products WHERE id = 3) AS stock_3;
-- Без змін: 15 | 6

CALL place_order(3, 1, 100);
-- ERROR:  Недостатньо на складі: є 6, потрібно 100
-- CONTEXT:  PL/pgSQL function place_order(integer,integer,integer) line 16 at RAISE
SELECT (SELECT COUNT(*) FROM orders) AS orders_cnt, (SELECT stock_quantity FROM products WHERE id = 3) AS stock_3;
-- Без змін: 15 | 6


-- Завдання 2. Зрозуміле повідомлення замість системної помилки
CALL place_order(3, 99, 1);
-- Системна помилка зовнішнього ключа (до додавання блоку EXCEPTION):
-- ERROR:  insert or update on table "orders" violates foreign key constraint "orders_client_id_fkey"
-- DETAIL:  Key (client_id)=(99) is not present in table "clients".
SELECT (SELECT COUNT(*) FROM orders) AS orders_cnt, (SELECT stock_quantity FROM products WHERE id = 3) AS stock_3;
-- Без змін: 15 | 6

CREATE OR REPLACE PROCEDURE place_order(p_product_id INTEGER, p_client_id INTEGER, p_qty INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_stock INTEGER;
BEGIN
    IF p_qty IS NULL OR p_qty <= 0 THEN
        RAISE EXCEPTION 'Кількість має бути додатною, отримано %', p_qty;
    END IF;

    SELECT stock_quantity INTO v_stock FROM products WHERE id = p_product_id FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Товару з id % не існує', p_product_id;
    END IF;

    IF v_stock < p_qty THEN
        RAISE EXCEPTION 'Недостатньо на складі: є %, потрібно %', v_stock, p_qty;
    END IF;

    BEGIN
        INSERT INTO orders (product_id, client_id, order_date, quantity)
        VALUES (p_product_id, p_client_id, CURRENT_DATE, p_qty);
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Клієнта з id % не існує', p_client_id;
    END;

    UPDATE products SET stock_quantity = stock_quantity - p_qty WHERE id = p_product_id;

    RAISE NOTICE 'Замовлено % шт., залишок %', p_qty, v_stock - p_qty;
END;
$$;

CALL place_order(3, 99, 1);
-- Після додавання блоку EXCEPTION:
-- ERROR:  Клієнта з id 99 не існує
-- CONTEXT:  PL/pgSQL function place_order(integer,integer,integer) line 24 at RAISE
SELECT (SELECT COUNT(*) FROM orders) AS orders_cnt, (SELECT stock_quantity FROM products WHERE id = 3) AS stock_3;
-- Без змін: 15 | 6


-- Завдання 3. Порційна обробка з COMMIT
CREATE TABLE products_price_backup AS SELECT id, price FROM products;

CREATE PROCEDURE reprice_products(p_percent NUMERIC, p_max NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_new NUMERIC;
BEGIN
    FOR r IN SELECT id, price FROM products ORDER BY id LOOP
        v_new := round(r.price::numeric * (1 + p_percent / 100), 2);
        IF v_new > p_max THEN
            RAISE EXCEPTION 'Ціна товару % перевищила б межу %: %', r.id, p_max, v_new;
        END IF;
        UPDATE products SET price = v_new WHERE id = r.id;
        COMMIT;
    END LOOP;
END;
$$;

SELECT id, price FROM products WHERE id IN (1, 2, 12, 13, 14) ORDER BY id;
-- ДО: (1, 299), (2, 899), (12, 420), (13, 3200), (14, 980)

-- Виконати окремо (у pgAdmin виділити лише цей рядок і натиснути F5)
CALL reprice_products(10, 3000);
-- ERROR:  Ціна товару 13 перевищила б межу 3000: 3520.00
-- CONTEXT:  PL/pgSQL function reprice_products(numeric,numeric) line 9 at RAISE

SELECT id, price FROM products WHERE id IN (1, 2, 12, 13, 14) ORDER BY id;
-- ПІСЛЯ: (1, 328.9), (2, 988.9), (12, 462) змінені; (13, 3200), (14, 980) без змін

SELECT COUNT(*) AS changed, MIN(p.id) AS min_id, MAX(p.id) AS max_id
FROM products p JOIN products_price_backup b USING (id) WHERE p.price <> b.price;
-- Результат: змінено 12 рядків, з id 1 по 12


-- Завдання 4а. Пастка: CALL усередині явної транзакції
-- Виконати окремо
BEGIN;
CALL reprice_products(10, 100000);
-- ERROR:  invalid transaction termination
-- CONTEXT:  PL/pgSQL function reprice_products(numeric,numeric) line 12 at COMMIT
ROLLBACK;

SELECT COUNT(*) AS changed FROM products p JOIN products_price_backup b USING (id) WHERE p.price <> b.price;
-- Результат: 12 (як і після завдання 3, нічого не змінилось)


-- Завдання 4б. Пастка: COMMIT усередині блоку з EXCEPTION
CREATE OR REPLACE PROCEDURE place_order(p_product_id INTEGER, p_client_id INTEGER, p_qty INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_stock INTEGER;
BEGIN
    IF p_qty IS NULL OR p_qty <= 0 THEN
        RAISE EXCEPTION 'Кількість має бути додатною, отримано %', p_qty;
    END IF;

    SELECT stock_quantity INTO v_stock FROM products WHERE id = p_product_id FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Товару з id % не існує', p_product_id;
    END IF;

    IF v_stock < p_qty THEN
        RAISE EXCEPTION 'Недостатньо на складі: є %, потрібно %', v_stock, p_qty;
    END IF;

    BEGIN
        INSERT INTO orders (product_id, client_id, order_date, quantity)
        VALUES (p_product_id, p_client_id, CURRENT_DATE, p_qty);
        COMMIT;
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Клієнта з id % не існує', p_client_id;
    END;

    UPDATE products SET stock_quantity = stock_quantity - p_qty WHERE id = p_product_id;

    RAISE NOTICE 'Замовлено % шт., залишок %', p_qty, v_stock - p_qty;
END;
$$;

-- Виконати окремо
CALL place_order(5, 1, 1);
-- ERROR:  cannot commit while a subtransaction is active
-- CONTEXT:  PL/pgSQL function place_order(integer,integer,integer) line 22 at COMMIT
SELECT (SELECT COUNT(*) FROM orders) AS orders_cnt, (SELECT stock_quantity FROM products WHERE id = 5) AS stock_5;
-- Без змін: 15 | 10

-- Повернення процедури до робочого стану
CREATE OR REPLACE PROCEDURE place_order(p_product_id INTEGER, p_client_id INTEGER, p_qty INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_stock INTEGER;
BEGIN
    IF p_qty IS NULL OR p_qty <= 0 THEN
        RAISE EXCEPTION 'Кількість має бути додатною, отримано %', p_qty;
    END IF;

    SELECT stock_quantity INTO v_stock FROM products WHERE id = p_product_id FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Товару з id % не існує', p_product_id;
    END IF;

    IF v_stock < p_qty THEN
        RAISE EXCEPTION 'Недостатньо на складі: є %, потрібно %', v_stock, p_qty;
    END IF;

    BEGIN
        INSERT INTO orders (product_id, client_id, order_date, quantity)
        VALUES (p_product_id, p_client_id, CURRENT_DATE, p_qty);
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Клієнта з id % не існує', p_client_id;
    END;

    UPDATE products SET stock_quantity = stock_quantity - p_qty WHERE id = p_product_id;

    RAISE NOTICE 'Замовлено % шт., залишок %', p_qty, v_stock - p_qty;
END;
$$;


-- Завдання 5 (додаткове). Те саме без COMMIT
UPDATE products p SET price = b.price FROM products_price_backup b WHERE b.id = p.id;
-- UPDATE 29

SELECT COUNT(*) AS changed FROM products p JOIN products_price_backup b USING (id) WHERE p.price <> b.price;
-- Результат: 0 (ціни повернуто до початкових)

CREATE OR REPLACE PROCEDURE reprice_products(p_percent NUMERIC, p_max NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_new NUMERIC;
BEGIN
    FOR r IN SELECT id, price FROM products ORDER BY id LOOP
        v_new := round(r.price::numeric * (1 + p_percent / 100), 2);
        IF v_new > p_max THEN
            RAISE EXCEPTION 'Ціна товару % перевищила б межу %: %', r.id, p_max, v_new;
        END IF;
        UPDATE products SET price = v_new WHERE id = r.id;
    END LOOP;
END;
$$;

SELECT id, price FROM products WHERE id IN (1, 2, 12, 13, 14) ORDER BY id;
-- ДО: (1, 299), (2, 899), (12, 420), (13, 3200), (14, 980)

-- Виконати окремо
CALL reprice_products(10, 3000);
-- ERROR:  Ціна товару 13 перевищила б межу 3000: 3520.00
-- CONTEXT:  PL/pgSQL function reprice_products(numeric,numeric) line 9 at RAISE

SELECT id, price FROM products WHERE id IN (1, 2, 12, 13, 14) ORDER BY id;
-- ПІСЛЯ: усі п'ять цін без змін: 299, 899, 420, 3200, 980

SELECT COUNT(*) AS changed FROM products p JOIN products_price_backup b USING (id) WHERE p.price <> b.price;
-- Результат: 0 (без COMMIT скасувався весь виклик, навіть рядки 1-12)

DROP TABLE products_price_backup;
