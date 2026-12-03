
-- Практична робота 14
-- Створення та відкат транзакцій у SQLite

-- Завдання 1. Успішна транзакція
BEGIN TRANSACTION;

INSERT INTO loans (book_id, reader_id, loan_date, return_date)
VALUES (1, 1, '2026-11-11', NULL);

UPDATE books
SET copies_count = copies_count - 1
WHERE id = 1;

COMMIT;

-- Завдання 2. Відкат змін
BEGIN TRANSACTION;

UPDATE books
SET copies_count = copies_count + 10
WHERE id = 1;

ROLLBACK;

-- Завдання 3. Перевірка незбережених змін
BEGIN TRANSACTION;

UPDATE books
SET copies_count = copies_count + 1
WHERE id = 1;

SELECT id, title, copies_count
FROM books
WHERE id = 1;

ROLLBACK;

-- Завдання 4. Помилка UNIQUE та повний відкат
BEGIN TRANSACTION;

UPDATE books
SET copies_count = copies_count + 1
WHERE id = 1;

-- Очікувана помилка UNIQUE:
-- INSERT INTO books (title, author, publication_year, genre, copies_count)
-- VALUES ('Кобзар', 'Тарас Шевченко', 1840, 'поезія', 1);

ROLLBACK;

-- Завдання 5. Помилка UNIQUE та збереження першої зміни
BEGIN TRANSACTION;

UPDATE books
SET copies_count = copies_count + 1
WHERE id = 1;

-- Очікувана помилка UNIQUE:
-- INSERT INTO books (title, author, publication_year, genre, copies_count)
-- VALUES ('Кобзар', 'Тарас Шевченко', 1840, 'поезія', 1);

COMMIT;

-- Перевірка кінцевого результату
SELECT id, title, copies_count
FROM books
WHERE id = 1;

SELECT *
FROM loans
ORDER BY id DESC
LIMIT 1;
