
-- Практична робота №21

-- ЗАВДАННЯ 1. Функція обчислення ціни за день

CREATE OR REPLACE FUNCTION price_per_day(
    p_price REAL,
    p_days INTEGER
)
RETURNS REAL AS $$
BEGIN
    RETURN p_price / p_days;
END;
$$ LANGUAGE plpgsql;

SELECT
    type,
    price,
    duration_days,
    price_per_day(price, duration_days) AS calculated_price_per_day
FROM memberships;


-- ЗАВДАННЯ 2. Функція з умовами

CREATE OR REPLACE FUNCTION price_category(p_price REAL)
RETURNS TEXT AS $$
BEGIN
    IF p_price IS NULL THEN
        RETURN 'Не вказано';
    ELSIF p_price < 1000 THEN
        RETURN 'Бюджетний';
    ELSIF p_price < 5000 THEN
        RETURN 'Стандартний';
    ELSE
        RETURN 'Преміум';
    END IF;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

SELECT type, price, price_category(price) AS category
FROM memberships
ORDER BY price;


-- ЗАВДАННЯ 3. Функція, яка повертає таблицю

CREATE OR REPLACE FUNCTION memberships_from_price(p_min_price REAL)
RETURNS TABLE(
    id INTEGER,
    type TEXT,
    duration_days INTEGER,
    price REAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT m.id, m.type, m.duration_days, m.price
    FROM memberships AS m
    WHERE m.price >= p_min_price
    ORDER BY m.price;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM memberships_from_price(1000);


-- ЗАВДАННЯ 4. Перевірка COMMIT у функції

CREATE OR REPLACE FUNCTION test_commit()
RETURNS TEXT AS $$
BEGIN
    COMMIT;
    RETURN 'Транзакцію завершено';
END;
$$ LANGUAGE plpgsql;

-- Виклик SELECT test_commit(); викликає помилку:
-- ERROR: invalid transaction termination
-- CONTEXT: PL/pgSQL function test_commit() line 3 at COMMIT
-- SQL state: 2D000


-- ЗАВДАННЯ 5. Використання функції у WHERE

SELECT id, type, price
FROM memberships
WHERE price_category(price) = 'Преміум';

-- Порівняння з CASE

SELECT id, type, price
FROM memberships
WHERE CASE
    WHEN price IS NULL THEN 'Не вказано'
    WHEN price < 1000 THEN 'Бюджетний'
    WHEN price < 5000 THEN 'Стандартний'
    ELSE 'Преміум'
END = 'Преміум';


-- ЗАВДАННЯ 6. Функція підрахунку абонементів

-- Початковий варіант із помилкою:
-- COUNT(*) повертає BIGINT, а не INTEGER.

-- CREATE OR REPLACE FUNCTION membership_counts()
-- RETURNS TABLE(
--     membership_type TEXT,
--     total_count INTEGER
-- ) AS $$
-- BEGIN
--     RETURN QUERY
--     SELECT m.type, COUNT(*)
--     FROM memberships AS m
--     GROUP BY m.type
--     ORDER BY m.type;
-- END;
-- $$ LANGUAGE plpgsql;

-- Помилка під час виклику:
-- ERROR: structure of query does not match function result type
-- Returned type bigint does not match expected type integer
-- SQL state: 42804


-- Виправлений варіант:

CREATE OR REPLACE FUNCTION membership_counts()
RETURNS TABLE(
    membership_type TEXT,
    total_count INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT m.type, COUNT(*)::INTEGER
    FROM memberships AS m
    GROUP BY m.type
    ORDER BY m.type;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM membership_counts();


-- Перевірка типів даних

SELECT
    pg_typeof(type) AS type_column,
    pg_typeof(price) AS price_column
FROM memberships
LIMIT 1;

SELECT pg_typeof(COUNT(*)) AS count_type
FROM memberships;
