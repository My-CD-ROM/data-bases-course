
-- Практична робота №11
-- Варіант 1: Бібліотека
-- Дослідницьке питання:
-- Які книги мають найбільший попит серед читачів?

-- Завдання 1. Створення таблиці бронювань

CREATE TABLE reservations (
    id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL REFERENCES books(id),
    reader_id INTEGER NOT NULL REFERENCES readers(id),
    reservation_date TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'cancelled', 'fulfilled')),
    queue_position INTEGER NOT NULL CHECK (queue_position > 0),
    UNIQUE (book_id, reader_id)
);

INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
VALUES
(1, 1, '2026-10-01', 'active', 1),
(1, 2, '2026-10-02', 'active', 2),
(1, 3, '2026-10-03', 'active', 3),
(2, 1, '2026-10-04', 'active', 1),
(2, 4, '2026-10-05', 'active', 2),
(3, 2, '2026-10-06', 'active', 1),
(4, 5, '2026-10-07', 'active', 1),
(4, 6, '2026-10-08', 'active', 2);

-- Завдання 2. JOIN + GROUP BY

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS reservation_count
FROM reservations
JOIN books ON reservations.book_id = books.id
JOIN readers ON reservations.reader_id = readers.id
GROUP BY books.id;

-- Завдання 3. HAVING

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS reservation_count
FROM reservations
JOIN books ON reservations.book_id = books.id
JOIN readers ON reservations.reader_id = readers.id
GROUP BY books.id
HAVING COUNT(reservations.id) > 1;

-- Завдання 4. WHERE + JOIN + GROUP BY + HAVING

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS reservation_count
FROM reservations
JOIN books ON reservations.book_id = books.id
JOIN readers ON reservations.reader_id = readers.id
WHERE reservations.reservation_date >= '2026-10-04'
AND reservations.status = 'active'
GROUP BY books.id
HAVING COUNT(reservations.id) > 1;

-- Завдання 5а. Додавання книги-двійника

INSERT INTO books
(title, author, publication_year, genre, copies_count)
VALUES
('Кобзар', 'Автор-двійник', 2026, 'Тест', 1);

INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
SELECT id, 6, '2026-10-09', 'active', 1
FROM books
WHERE title = 'Кобзар'
AND author = 'Автор-двійник';

-- Групування за ID

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS reservation_count
FROM books
JOIN reservations ON reservations.book_id = books.id
GROUP BY books.id
HAVING COUNT(reservations.id) > 1;

-- Групування за назвою

SELECT
    books.title,
    COUNT(reservations.id) AS reservation_count
FROM books
JOIN reservations ON reservations.book_id = books.id
GROUP BY books.title
HAVING COUNT(reservations.id) > 1;

-- Завдання 5б. LEFT JOIN

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS reservation_count
FROM books
LEFT JOIN reservations
    ON reservations.book_id = books.id
LEFT JOIN readers
    ON reservations.reader_id = readers.id
WHERE reservations.reservation_date >= '2026-10-04'
AND reservations.status = 'active'
GROUP BY books.id
HAVING COUNT(reservations.id) > 1;
