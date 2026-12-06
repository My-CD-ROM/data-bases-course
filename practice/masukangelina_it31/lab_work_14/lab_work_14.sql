
-- ПРАКТИЧНА РОБОТА №14
-- Варіант: Бібліотека

-- ЗАВДАННЯ 1. Атомарна пара INSERT + UPDATE

BEGIN TRANSACTION;

INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
VALUES
(1, 6, '2026-11-11', 'active', 4);

UPDATE books
SET copies_count = copies_count + 1
WHERE id = 1;

COMMIT;

SELECT * FROM reservations
WHERE book_id = 1 AND reader_id = 6;


-- ЗАВДАННЯ 2. Свідомий ROLLBACK

BEGIN TRANSACTION;

UPDATE books
SET copies_count = copies_count + 10
WHERE id = 1;

ROLLBACK;

SELECT id, title, copies_count
FROM books
WHERE id = 1;


-- ЗАВДАННЯ 3. Проміжний стан

BEGIN TRANSACTION;

UPDATE books
SET copies_count = copies_count + 5
WHERE id = 1;

SELECT id, title, copies_count
FROM books
WHERE id = 1;

ROLLBACK;


-- ЗАВДАННЯ 4. Помилка всередині транзакції

BEGIN TRANSACTION;

INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
VALUES
(5, 6, '2026-11-12', 'active', 1);

-- Очікувана помилка UNIQUE:
INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
VALUES
(5, 6, '2026-11-13', 'active', 2);

SELECT *
FROM reservations
WHERE book_id = 5 AND reader_id = 6;

ROLLBACK;

SELECT *
FROM reservations
WHERE book_id = 5 AND reader_id = 6;


-- ЗАВДАННЯ 5. Забутий ROLLBACK

BEGIN TRANSACTION;

INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
VALUES
(5, 6, '2026-11-14', 'active', 1);

-- Очікувана помилка UNIQUE:
INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
VALUES
(5, 6, '2026-11-15', 'active', 2);

COMMIT;

SELECT *
FROM reservations
WHERE book_id = 5 AND reader_id = 6;
