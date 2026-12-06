-- Практика 21. Функції у PostgreSQL (PL/pgSQL)
-- Варіант 2, інтернет-магазин одягу. База: clothing_store_db (стан після практики 20)
-- Виконувати у Query Tool частинами; команди з поміткою "Виконати окремо" дають помилку.

-- Завдання 1. Скалярна функція з обчисленням: ціна зі знижкою
CREATE OR REPLACE FUNCTION discount_price(p_price REAL, p_percent INTEGER DEFAULT 10)
RETURNS NUMERIC AS $$
BEGIN
    RETURN round((p_price * (100 - p_percent) / 100.0)::numeric, 2);
END;
$$ LANGUAGE plpgsql IMMUTABLE;

SELECT id, name, price, discount_price(price) AS price_minus_10, discount_price(price, 25) AS price_minus_25
FROM products ORDER BY id;
-- Результат: 29 рядків, наприклад (id | price | -10% | -25%):
-- 1 | 299 | 269.10 | 224.25 ; 3 | 2499 | 2249.10 | 1874.25 ; 24 | 3400 | 3060.00 | 2550.00


-- Завдання 2. Скалярна функція з умовною логікою: ціновий сегмент
CREATE OR REPLACE FUNCTION price_segment(p_price REAL)
RETURNS TEXT AS $$
BEGIN
    IF p_price IS NULL THEN
        RETURN 'невідомо';
    ELSIF p_price < 500 THEN
        RETURN 'бюджетний';
    ELSIF p_price <= 1500 THEN
        RETURN 'середній';
    ELSE
        RETURN 'преміум';
    END IF;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

SELECT id, name, price, price_segment(price) FROM products ORDER BY price, id;
-- Результат: 29 рядків: бюджетний - 7 (220..480), середній - 16 (520..1450),
-- преміум - 6 (1899..3400)

-- Перевірка граничних значень і NULL
SELECT v AS price, price_segment(v::REAL)
FROM (VALUES (499.99), (500), (1500), (1500.01), (NULL)) AS t(v);
-- 499.99 | бюджетний
-- 500     | середній
-- 1500    | середній
-- 1500.01 | преміум
-- NULL    | невідомо


-- Завдання 3. Функція, що повертає таблицю
CREATE OR REPLACE FUNCTION products_by_category(p_category TEXT)
RETURNS TABLE(id INTEGER, name TEXT, price REAL, stock_quantity INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT p.id, p.name, p.price, p.stock_quantity
    FROM products p
    WHERE p.category = p_category
    ORDER BY p.id;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT * FROM products_by_category('Куртки');
-- id | name | price | stock_quantity (4 рядки)
-- 3 | Куртка зимова | 2499 | 6
-- 22 | Жилет утеплений | 1190 | 8
-- 25 | Жилет джинсовий | 960 | 7
-- 26 | Парка зимова | 2750 | 3

SELECT id, name, price, stock_quantity FROM products WHERE category = 'Куртки' ORDER BY id;
-- Ті самі 4 рядки з тими самими значеннями

-- Звірка: рядки, які є тільки в одному з двох результатів
(SELECT * FROM products_by_category('Куртки')
 EXCEPT
 SELECT id, name, price, stock_quantity FROM products WHERE category = 'Куртки')
UNION ALL
(SELECT id, name, price, stock_quantity FROM products WHERE category = 'Куртки'
 EXCEPT
 SELECT * FROM products_by_category('Куртки'));
-- Результат: 0 рядків (відмінностей немає)


-- Завдання 4. Свідома помилка: COMMIT усередині функції
CREATE OR REPLACE FUNCTION restock_with_commit(p_id INTEGER)
RETURNS VOID AS $$
BEGIN
    UPDATE products SET stock_quantity = stock_quantity + 1 WHERE id = p_id;
    COMMIT;
END;
$$ LANGUAGE plpgsql;

SELECT stock_quantity FROM products WHERE id = 3;
-- Результат: 6

-- Виконати окремо
SELECT restock_with_commit(3);
-- Точний текст помилки:
-- ERROR:  invalid transaction termination
-- CONTEXT:  PL/pgSQL function restock_with_commit(integer) line 4 at COMMIT

SELECT stock_quantity FROM products WHERE id = 3;
-- Результат: 6 (UPDATE всередині функції скасовано разом із помилкою)


-- Завдання 5. Власна функція у WHERE
SELECT id, name, price FROM products
WHERE price_segment(price) = 'преміум'
ORDER BY price DESC;
-- Результат (6 рядків): 24 Чоботи шкіряні 3400; 13 Пальто осіннє 3200; 26 Парка зимова 2750;
-- 3 Куртка зимова 2499; 28 Плащ демісезонний 2100; 5 Кросівки спортивні 1899

-- Той самий відбір через CASE
SELECT id, name, price FROM products
WHERE CASE
          WHEN price IS NULL THEN 'невідомо'
          WHEN price < 500 THEN 'бюджетний'
          WHEN price <= 1500 THEN 'середній'
          ELSE 'преміум'
      END = 'преміум'
ORDER BY price DESC;
-- Ті самі 6 рядків


-- Завдання 6. Точний збіг типів у RETURN QUERY
CREATE OR REPLACE FUNCTION category_counts()
RETURNS TABLE(category TEXT, total INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT p.category, COUNT(*) FROM products p GROUP BY p.category ORDER BY p.category;
END;
$$ LANGUAGE plpgsql STABLE;

-- Виконати окремо
SELECT * FROM category_counts();
-- Точний текст помилки:
-- ERROR:  structure of query does not match function result type
-- DETAIL:  Returned type bigint does not match expected type integer in column 2.
-- CONTEXT:  SQL statement "SELECT p.category, COUNT(*) FROM products p GROUP BY p.category ORDER BY p.category"
-- PL/pgSQL function category_counts() line 3 at RETURN QUERY

-- Спосіб 1: приведення COUNT(*)::INTEGER
CREATE OR REPLACE FUNCTION category_counts()
RETURNS TABLE(category TEXT, total INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT p.category, COUNT(*)::INTEGER FROM products p GROUP BY p.category ORDER BY p.category;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT * FROM category_counts();
-- Результат (14 рядків): Аксесуари 6, Блузи 1, Взуття 3, Джинси 1, Куртки 4, Пальто 2, Светри 2,
-- Сорочки 1, Спідниці 1, Сукні 1, Футболки 3, Худі 1, Шорти 1, Штани 2

-- Спосіб 2: тип BIGINT в оголошенні (тип результату змінюється, тому окрема функція)
CREATE OR REPLACE FUNCTION category_counts_bigint()
RETURNS TABLE(category TEXT, total BIGINT) AS $$
BEGIN
    RETURN QUERY
    SELECT p.category, COUNT(*) FROM products p GROUP BY p.category ORDER BY p.category;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT * FROM category_counts_bigint();
-- Результат (14 рядків): Аксесуари 6, Блузи 1, Взуття 3, Джинси 1, Куртки 4, Пальто 2, Светри 2,
-- Сорочки 1, Спідниці 1, Сукні 1, Футболки 3, Худі 1, Шорти 1, Штани 2

-- Перевірка типів інших колонок
SELECT column_name, data_type FROM information_schema.columns
WHERE table_name = 'products' ORDER BY ordinal_position;
-- id integer, name text, category text, size text, price real, stock_quantity integer,
-- price_with_vat real, low_stock boolean
-- У products_by_category оголошені типи (INTEGER, TEXT, REAL, INTEGER) збігаються з типами колонок.
