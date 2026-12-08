PRAGMA foreign_keys = ON;

--Task1
BEGIN;

INSERT INTO loans (book_id, reader_id, loan_date, return_date)
VALUES (2, 1, '2026-12-07', NULL);

UPDATE books
SET copies_count = copies_count - 1
WHERE id = 2;

COMMIT;

SELECT id, title, copies_count
FROM books
WHERE id = 2;

SELECT *
FROM loans
WHERE id = (SELECT MAX(id) FROM loans);

--Task2
BEGIN;

UPDATE books
SET copies_count = copies_count + 10
WHERE id = 2;

SELECT id, title, copies_count
FROM books
WHERE id = 2;

ROLLBACK;

SELECT id, title, copies_count
FROM books
WHERE id = 2;

--Task3
BEGIN;

UPDATE books
SET copies_count = copies_count + 2
WHERE id = 2;

SELECT id, title, copies_count
FROM books
WHERE id = 2;

ROLLBACK;

--Task4
BEGIN;

UPDATE books
SET copies_count = copies_count + 1
WHERE id = 2;

INSERT INTO books (title, author, genre, publication_year, copies_count)
VALUES ('Тестова книга', 'Тестовий автор', 'Поезія', 2026, 1);

SELECT id, title, copies_count
FROM books
WHERE id = 2;

ROLLBACK;

SELECT id, title, copies_count
FROM books
WHERE id = 2;

SELECT *
FROM books
WHERE title = 'Тестова книга';

--Task5
BEGIN;

UPDATE books
SET copies_count = copies_count + 1
WHERE id = 2;

INSERT INTO books (title, author, genre, publication_year, copies_count)
VALUES ('Тестова книга', 'Тестовий автор', 'Поезія', 2026, 1);

COMMIT;

SELECT id, title, copies_count
FROM books
WHERE id = 2;

SELECT *
FROM books
WHERE title = 'Тестова книга';