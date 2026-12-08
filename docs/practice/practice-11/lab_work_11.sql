PRAGMA foreign_keys = ON;

CREATE TABLE reservations (
    id INTEGER PRIMARY KEY,
    book_id INTEGER NOT NULL,
    reader_id INTEGER NOT NULL,
    reservation_date TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'active'
        CHECK(status IN ('active', 'completed', 'cancelled')),
    queue_position INTEGER NOT NULL CHECK(queue_position > 0),
    FOREIGN KEY (book_id) REFERENCES books(id),
    FOREIGN KEY (reader_id) REFERENCES readers(id),
    UNIQUE (book_id, reader_id)
);

INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
VALUES
(2, 1, '2026-11-20', 'active', 1),
(2, 2, '2026-11-21', 'active', 2),
(2, 3, '2026-11-22', 'cancelled', 3),
(3, 1, '2026-11-23', 'active', 1),
(3, 4, '2026-11-24', 'active', 2),
(4, 2, '2026-11-25', 'cancelled', 1),
(5, 3, '2026-11-26', 'active', 1),
(5, 5, '2026-11-27', 'cancelled', 2);

--Task2

SELECT
    books.id AS book_id,
    books.title,
    COUNT(reservations.id) AS reservations_count
FROM reservations
JOIN books ON reservations.book_id = books.id
JOIN readers ON reservations.reader_id = readers.id
GROUP BY books.id, books.title;

--Task3

SELECT
    books.id AS book_id,
    books.title,
    COUNT(reservations.id) AS reservations_count
FROM reservations
JOIN books ON reservations.book_id = books.id
JOIN readers ON reservations.reader_id = readers.id
GROUP BY books.id, books.title
HAVING COUNT(reservations.id) >= 2;

--Task4

SELECT
    books.id AS book_id,
    books.title,
    COUNT(reservations.id) AS active_reservations
FROM reservations
JOIN books ON reservations.book_id = books.id
JOIN readers ON reservations.reader_id = readers.id
WHERE reservations.status = 'active'
GROUP BY books.id, books.title
HAVING COUNT(reservations.id) >= 2;

--Task5a

INSERT INTO books
(id, title, author, genre, publication_year, copies_count)
VALUES
(8, 'Кобзар', 'Тарас Шевченко', 'Поезія (друге видання)', 1840, 2);

INSERT INTO reservations
(book_id, reader_id, reservation_date, status, queue_position)
VALUES
(8, 6, '2026-11-28', 'active', 1),
(8, 7, '2026-11-29', 'active', 2);

--Task5a

SELECT
    books.id,
    books.title,
    COUNT(reservations.id) AS reservations_count
FROM books
JOIN reservations ON books.id = reservations.book_id
GROUP BY books.id, books.title
HAVING COUNT(reservations.id) >= 2;

--Task5a

SELECT
    books.title,
    COUNT(reservations.id) AS reservations_count
FROM books
JOIN reservations ON books.id = reservations.book_id
GROUP BY books.title
HAVING COUNT(reservations.id) >= 2;

--Task5b

SELECT
    books.id AS book_id,
    books.title,
    COUNT(reservations.id) AS active_reservations
FROM books
LEFT JOIN reservations ON books.id = reservations.book_id
LEFT JOIN readers ON reservations.reader_id = readers.id
WHERE reservations.status = 'active'
GROUP BY books.id, books.title
HAVING COUNT(reservations.id) >= 2;