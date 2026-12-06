
-- ПРАКТИЧНА РОБОТА №13
-- Варіант: Бібліотека

-- ЗАВДАННЯ 1. printf() для числової колонки

SELECT
    id,
    title,
    copies_count AS raw_value,
    printf('%d прим.', copies_count) AS formatted_value
FROM books;


-- ЗАВДАННЯ 2. printf() з вирівнюванням

SELECT
    id,
    title,
    copies_count,
    printf('%05d прим.', copies_count) AS formatted_value
FROM books;


-- ЗАВДАННЯ 3. Зсув дати на 7 днів

SELECT
    id,
    book_id,
    reservation_date,
    date(reservation_date, '+7 days') AS extended_date
FROM reservations;


-- ЗАВДАННЯ 4. Групування бронювань за місяцями

SELECT
    strftime('%Y-%m', reservation_date) AS reservation_month,
    COUNT(*) AS total_reservations
FROM reservations
GROUP BY strftime('%Y-%m', reservation_date)
ORDER BY reservation_month;


-- ЗАВДАННЯ 5. Перевірка некоректної дати

SELECT
    'not-a-date' AS incorrect_date,
    date('not-a-date') AS date_result,
    strftime('%Y', 'not-a-date') AS year_result;
