
-- Практична робота №16
-- Імпорт даних із CSV у SQLite
-- Варіант №1: Бібліотека
-- Виконав: Ілля Басалик, ІТ-31

-- Завдання 1. Кількість книг до імпорту
SELECT COUNT(*) AS books_before_import
FROM books;

-- Завдання 2. Перевірка імпортованих даних у проміжній таблиці
-- CSV імпортовано через DB Browser for SQLite.
-- Назва проміжної таблиці: books_staging.
-- field1-field5 містять дані CSV.

SELECT *
FROM books_staging;

-- Завдання 3. Перенесення книг у головну таблицю.
-- Перший рядок CSV містить назви стовпців, тому його пропускаємо.

INSERT INTO books (
    title,
    author,
    publication_year,
    genre,
    copies_count
)
SELECT
    field1,
    field2,
    CAST(field3 AS INTEGER),
    field4,
    CAST(field5 AS INTEGER)
FROM books_staging
WHERE field1 <> 'title';

-- Перевірка кількості книг після імпорту
SELECT COUNT(*) AS books_after_import
FROM books;

-- Перевірка восьми останніх доданих книг
SELECT
    id,
    title,
    author,
    publication_year,
    genre,
    copies_count
FROM books
ORDER BY id DESC
LIMIT 8;

-- Завдання 4. Видалення проміжної таблиці
DROP TABLE books_staging;

-- Завдання 5. Прямий імпорт CSV у books
-- Перевірено на окремій копії lab_work_16_test.db.
-- DB Browser повідомив про невідповідність кількості стовпців.
-- У CSV 5 стовпців, у books 6 стовпців (разом з id).
