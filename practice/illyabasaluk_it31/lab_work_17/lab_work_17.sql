-- Практична робота №17
-- Варіант 1: Бібліотека
-- Імпорт, очищення та експорт CSV у SQLite

DROP TABLE IF EXISTS books_staging;

CREATE TABLE books_staging (
    title TEXT,
    author TEXT,
    publication_year TEXT,
    genre TEXT,
    copies_count TEXT
);

-- Завантаження тестових даних
INSERT INTO books_staging VALUES
('Кайдашева сім''я', 'Іван Нечуй-Левицький', '1879', 'Повість', '3'),
('Захар Беркут', 'Іван Франко', '1883', 'Історичний роман', '4'),
('Лісова пісня', 'Леся Українка', '1911', 'Драма', ''),
('Тіні забутих предків', 'Михайло Коцюбинський', '', 'Повість', '2'),
('Маруся Чурай', 'Ліна Костенко', '1979', 'Роман у віршах', 'багато'),
('Чорна рада', 'Пантелеймон Куліш', '1857', 'Історичний роман', '2'),
('Intermezzo', 'Михайло Коцюбинський', '1908', 'Новела', '1'),
('Земля', 'Ольга Кобилянська', '1902', 'Повість', ''),
('Місто', 'Валер''ян Підмогильний', '1928', 'Роман', '3'),
('Солодка Даруся', 'Марія Матіос', '2004', 'Роман', '2');

-- Перевірка порожніх значень
SELECT * FROM books_staging
WHERE publication_year IS NULL OR TRIM(publication_year) = '';

-- Перевірка некоректних чисел
SELECT * FROM books_staging
WHERE copies_count <> ''
AND copies_count NOT GLOB '[0-9]*';

-- Перевірка дублікатів
SELECT title, author, COUNT(*) AS duplicates
FROM books_staging
GROUP BY title, author
HAVING COUNT(*) > 1;

-- Додавання дубліката для демонстрації перевірки
INSERT INTO books_staging
VALUES ('Захар Беркут', 'Іван Франко', '1883', 'Історичний роман', '4');

-- Створення очищеної таблиці
DROP TABLE IF EXISTS books_clean_export;

CREATE TABLE books_clean_export AS
SELECT DISTINCT
    TRIM(title) AS title,
    NULLIF(TRIM(author), '') AS author,
    CAST(NULLIF(TRIM(publication_year), '') AS INTEGER) AS publication_year,
    NULLIF(TRIM(genre), '') AS genre,
    CASE
        WHEN TRIM(copies_count) <> ''
         AND TRIM(copies_count) NOT GLOB '*[^0-9]*'
        THEN CAST(TRIM(copies_count) AS INTEGER)
        ELSE NULL
    END AS copies_count
FROM books_staging
WHERE title IS NOT NULL
AND TRIM(title) <> '';

-- Перевірка очищених даних
SELECT * FROM books_clean_export;

-- Кількість очищених записів
SELECT COUNT(*) AS total_rows FROM books_clean_export;
