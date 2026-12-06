-- Практична 16. Імпорт даних із CSV у SQLite
-- Варіант 1: бібліотека

-- 1. Перевірка кількості книг до імпорту
SELECT COUNT(*) AS books_before_import FROM books;
-- Результат: 8

-- 2. Створення проміжної таблиці
CREATE TABLE books_staging (
    title TEXT,
    author TEXT,
    publication_year INTEGER,
    genre TEXT,
    copies_count INTEGER
);

-- 3. Імпорт CSV через DB Browser for SQLite:
-- File -> Import -> Table from CSV file
-- Під час імпорту було створено таблицю v1_new_rows
-- з полями field1-field5. Рядок заголовків також імпортувався.

-- 4. Перенесення даних у проміжну таблицю
-- Заголовок CSV пропускаємо, порожні числові значення перетворюємо на NULL.
INSERT INTO books_staging (
    title, author, publication_year, genre, copies_count
)
SELECT
    field1,
    field2,
    CAST(NULLIF(field3, '') AS INTEGER),
    field4,
    CAST(NULLIF(field5, '') AS INTEGER)
FROM v1_new_rows
WHERE field1 <> 'title';

-- 5. Перенесення даних з проміжної таблиці в основну
-- id створюється SQLite автоматично.
INSERT INTO books (
    title, author, publication_year, genre, copies_count
)
SELECT
    title, author, publication_year, genre, copies_count
FROM books_staging;

-- 6. Видалення тимчасових таблиць
DROP TABLE books_staging;
DROP TABLE v1_new_rows;

-- 7. Перевірка результату
SELECT COUNT(*) AS books_after_import FROM books;
-- Результат: 16 (було 8, додано 8)

SELECT id, title, author, publication_year, genre, copies_count
FROM books
ORDER BY id DESC
LIMIT 8;

-- 8. Перевірка відсутності тимчасових таблиць
SELECT name
FROM sqlite_master
WHERE type = 'table'
AND name IN ('books_staging', 'v1_new_rows');

-- 9. Перевірка невдалого прямого додавання:
-- Виконувалося окремо в копії test_import.db.
-- INSERT INTO books
-- VALUES ('Тестова книга', 'Тестовий автор', 2020, 'роман', 2);
-- Помилка: table books has 6 columns but 5 values were supplied.
