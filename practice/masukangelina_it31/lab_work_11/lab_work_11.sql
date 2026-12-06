
-- ==========================================
-- ПРАКТИЧНА РОБОТА №11
-- Варіант: Бібліотека
-- ==========================================

-- ДОСЛІДНИЦЬКЕ ПИТАННЯ:
-- Які книги мають найбільший попит серед читачів
-- і потребують додаткових примірників?

-- ЗАВДАННЯ 1. Створення таблиці reservations

CREATE TABLE reservations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    book_id INTEGER NOT NULL REFERENCES books(id),
    reader_id INTEGER NOT NULL REFERENCES readers(id),
    reservation_date TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'completed', 'cancelled')),
    queue_position INTEGER NOT NULL CHECK (queue_position > 0),
    UNIQUE (book_id, reader_id)
);

-- Наповнення таблиці

INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
VALUES
(1, 1, '2026-01-15', 'active', 1),
(1, 2, '2026-01-16', 'active', 2),
(1, 3, '2026-01-17', 'active', 3),
(2, 1, '2026-02-01', 'active', 1),
(2, 4, '2026-02-02', 'active', 2),
(3, 2, '2026-02-10', 'active', 1),
(3, 5, '2026-02-11', 'completed', 2),
(4, 3, '2026-02-15', 'active', 1);

-- Перевірка таблиці

SELECT * FROM reservations;


-- ЗАВДАННЯ 2. JOIN + GROUP BY + COUNT

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS total_reservations
FROM books
JOIN reservations ON books.id = reservations.book_id
GROUP BY books.id;


-- ЗАВДАННЯ 3. JOIN + GROUP BY + HAVING

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS total_reservations
FROM books
JOIN reservations ON books.id = reservations.book_id
GROUP BY books.id
HAVING COUNT(reservations.id) > 1;


-- ЗАВДАННЯ 4. WHERE + JOIN + GROUP BY + HAVING

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS total_reservations
FROM books
JOIN reservations ON books.id = reservations.book_id
WHERE reservations.reservation_date >= '2026-02-01'
GROUP BY books.id
HAVING COUNT(reservations.id) > 1;


-- ЗАВДАННЯ 5а. Додавання книги-двійника

INSERT INTO books (title, copies_count)
SELECT title, copies_count
FROM books
WHERE id = 1;

-- Два бронювання книги-двійника

INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
VALUES
((SELECT MAX(id) FROM books), 4, '2026-03-01', 'active', 1),
((SELECT MAX(id) FROM books), 6, '2026-03-02', 'active', 2);


-- Групування за ID

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS total
FROM books
JOIN reservations ON books.id = reservations.book_id
GROUP BY books.id
HAVING COUNT(reservations.id) > 1;


-- Групування за назвою

SELECT
    books.title,
    COUNT(reservations.id) AS total
FROM books
JOIN reservations ON books.id = reservations.book_id
GROUP BY books.title
HAVING COUNT(reservations.id) > 1;


-- ЗАВДАННЯ 5б. LEFT JOIN

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS total_reservations
FROM books
LEFT JOIN reservations ON books.id = reservations.book_id
WHERE reservations.reservation_date >= '2026-02-01'
GROUP BY books.id
HAVING COUNT(reservations.id) > 1;


-- Додаткова перевірка книг без бронювань

SELECT
    books.id,
    books.title
FROM books
LEFT JOIN reservations ON books.id = reservations.book_id
WHERE reservations.id IS NULL;


-- КОНТРОЛЬНЕ ПИТАННЯ:
-- JOIN двох книг із трьома продажами кожної утворить 6 рядків.
-- COUNT(*) порахує 6 рядків, а COUNT(DISTINCT books.id)
-- правильно порахує 2 книги.
