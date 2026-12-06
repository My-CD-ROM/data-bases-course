-- Практика 24. Реалізація тригерів у PostgreSQL
-- Варіант 2, інтернет-магазин одягу. База: clothing_store_db (стан після практики 23)
-- Журнал: products_log (зміни ціни). Перевірка: ціну не можна піднімати більш ніж на 50 % за один UPDATE.
-- Блоки CREATE FUNCTION виконувати цілком (до $$ LANGUAGE plpgsql;).
-- Команди з поміткою "Виконати окремо" дають помилку, запускати їх окремо.
-- id товару в журналі (31) у вашій базі може відрізнятися.
-- Завдання 1. Таблиця журналу
CREATE TABLE products_log (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INTEGER,
    action TEXT,
    old_price REAL,
    new_price REAL,
    logged_at TIMESTAMP DEFAULT now()
);


-- Завдання 2. AFTER-тригер для журналу змін
CREATE OR REPLACE FUNCTION log_price_change() RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO products_log (product_id, action, old_price, new_price)
        VALUES (NEW.id, 'INSERT', NULL, NEW.price);
    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.price IS DISTINCT FROM NEW.price THEN
            INSERT INTO products_log (product_id, action, old_price, new_price)
            VALUES (NEW.id, 'UPDATE', OLD.price, NEW.price);
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_price
AFTER INSERT OR UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION log_price_change();

SELECT COUNT(*) FROM products_log;
-- До змін журнал порожній: 0

INSERT INTO products (name, category, size, price, stock_quantity)
VALUES ('Куртка джинсова', 'Куртки', 'M', 1500, 12);
-- INSERT 0 1 (запис у журнал тригер зробить сам)

UPDATE products SET price = 1650 WHERE name = 'Куртка джинсова';
-- UPDATE 1

SELECT id, product_id, action, old_price, new_price FROM products_log ORDER BY id;
-- Результат (2 рядки), записані автоматично:
-- 1 | 31 | INSERT | NULL | 1500
-- 2 | 31 | UPDATE | 1500 | 1650
-- (id товару у вашій базі може відрізнятися)

UPDATE products SET stock_quantity = stock_quantity - 1 WHERE id = 1;
-- UPDATE 1 (змінилась лише кількість, ціна та сама, тому в журнал нічого не записано)

SELECT COUNT(*) FROM products_log;
-- Як і раніше: 2


-- Завдання 3. BEFORE-тригер для перевірки
CREATE OR REPLACE FUNCTION check_price_jump() RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' AND NEW.price > OLD.price * 1.5 THEN
        RAISE EXCEPTION 'Підвищення ціни товару % занадто велике: з % до % (максимум +50%%)',
            OLD.id, OLD.price, NEW.price;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_price
BEFORE INSERT OR UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION check_price_jump();


-- Завдання 4. Перевірка блокування
SELECT id, name, price FROM products WHERE id = 1;
-- (1, Футболка базова, 299)

-- Виконати окремо
UPDATE products SET price = price * 2 WHERE id = 1;
-- ERROR:  Підвищення ціни товару 1 занадто велике: з 299 до 598 (максимум +50%)
-- CONTEXT:  PL/pgSQL function check_price_jump() line 4 at RAISE

SELECT id, name, price FROM products WHERE id = 1;
-- (1, Футболка базова, 299), ціна не змінилась
SELECT COUNT(*) FROM products_log WHERE product_id = 1;
-- 0: заблокована спроба в журнал не потрапила


-- Завдання 5. Підсумкова перевірка обох тригерів разом
SELECT id, price FROM products WHERE id = 6;
-- (6, 275)
SELECT COUNT(*) AS log_rows FROM products_log;
-- 2

UPDATE products SET price = 300 WHERE id = 6;
-- UPDATE 1 (підвищення на 9 %, тригер перевірки пропустив)

SELECT id, price FROM products WHERE id = 6;
-- (6, 300)
SELECT COUNT(*) AS log_rows FROM products_log;
-- 3 (тригер журналу додав запис)

-- Виконати окремо
UPDATE products SET price = 1000 WHERE id = 6;
-- ERROR:  Підвищення ціни товару 6 занадто велике: з 300 до 1000 (максимум +50%)
-- CONTEXT:  PL/pgSQL function check_price_jump() line 4 at RAISE

SELECT id, price FROM products WHERE id = 6;
-- (6, 300), без змін
SELECT COUNT(*) AS log_rows FROM products_log;
-- 3, без змін: заблокована спроба в журнал не потрапила

SELECT id, product_id, action, old_price, new_price FROM products_log WHERE product_id = 6 ORDER BY id;
-- Результат (1 рядок): 3 | 6 | UPDATE | 275 | 300
