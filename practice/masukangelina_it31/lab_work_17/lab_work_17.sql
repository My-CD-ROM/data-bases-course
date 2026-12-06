-- Практична робота 17
-- Імпорт даних із CSV у SQLite

-- 1. Створення проміжної таблиці
CREATE TABLE books_staging (
    title TEXT,
    author TEXT,
    publication_year INTEGER,
    genre TEXT,
    copies_count INTEGER
);

-- 2. Перевірка кількості імпортованих рядків
SELECT COUNT(*) AS total_rows
FROM books_staging;

-- 3. Перевірка порожніх значень
SELECT
    SUM(title IS NULL OR title = '') AS empty_title,
    SUM(author IS NULL OR author = '') AS empty_author,
    SUM(publication_year IS NULL) AS empty_year,
    SUM(genre IS NULL OR genre = '') AS empty_genre,
    SUM(copies_count IS NULL) AS empty_copies
FROM books_staging;

-- 4. Пошук дублікатів
SELECT title, author, publication_year, genre, copies_count,
       COUNT(*) AS duplicate_count
FROM books_staging
GROUP BY title, author, publication_year, genre, copies_count
HAVING COUNT(*) > 1;

-- 5. Перевірка структури основної таблиці
PRAGMA table_info(books);

-- 6. Кількість записів до імпорту
SELECT COUNT(*) AS books_before, MAX(id) AS max_id_before
FROM books;

-- 7. Додавання унікальних записів
-- Порожній рік перетворюється на NULL
INSERT INTO books (title, author, publication_year, genre, copies_count)
SELECT DISTINCT
    title,
    author,
    NULLIF(publication_year, ''),
    genre,
    copies_count
FROM books_staging;

-- 8. Перевірка після імпорту
SELECT COUNT(*) AS books_after, MAX(id) AS max_id_after
FROM books;

-- 9. Перевірка записів без року видання
SELECT id, title, publication_year
FROM books
WHERE publication_year IS NULL
ORDER BY id;

-- 10. Запит для експорту нових записів у CSV
SELECT id, title, author, publication_year, genre, copies_count
FROM books
WHERE id > 16
ORDER BY id;

-- 11. Видалення проміжної таблиці після завершення імпорту
DROP TABLE books_staging;
