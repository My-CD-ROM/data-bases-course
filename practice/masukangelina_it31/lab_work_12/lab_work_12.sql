
-- ПРАКТИЧНА РОБОТА №12
-- Варіант: Бібліотека

-- ЗАВДАННЯ 1. ORDER BY за однією колонкою

SELECT id, book_id, reader_id, reservation_date, status
FROM reservations
ORDER BY reservation_date DESC;


-- ЗАВДАННЯ 2. ORDER BY за двома колонками

SELECT id, book_id, reader_id, status, reservation_date
FROM reservations
ORDER BY status ASC, reservation_date DESC;


-- ЗАВДАННЯ 3. Три найновіші бронювання

SELECT id, book_id, reader_id, reservation_date, status
FROM reservations
ORDER BY reservation_date DESC
LIMIT 3;


-- ЗАВДАННЯ 4а. DISTINCT

SELECT DISTINCT status
FROM reservations;


-- ЗАВДАННЯ 4б. BETWEEN

SELECT id, book_id, reservation_date
FROM reservations
WHERE reservation_date BETWEEN '2026-02-01' AND '2026-02-28';


-- ЗАВДАННЯ 5. LIKE: велика літера

SELECT id, title
FROM books
WHERE title LIKE (
    SELECT upper(substr(title, 1, 1)) || '%'
    FROM books
    WHERE id = 1
);


-- LIKE: мала літера

SELECT id, title
FROM books
WHERE title LIKE (
    SELECT lower(substr(title, 1, 1)) || '%'
    FROM books
    WHERE id = 1
);

