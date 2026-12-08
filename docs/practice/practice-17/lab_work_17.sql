--Task1
CREATE TABLE staging_books (
    title TEXT,
    author TEXT,
    publication_year INTEGER,
    genre TEXT,
    copies_count INTEGER
);

.mode csv
.import v1_raw_rows.csv staging_books

DELETE FROM staging_books WHERE title = 'title';

SELECT COUNT(*) AS naive_import_count FROM staging_books;
SELECT * FROM staging_books LIMIT 1;

-- У моїй версії SQLite параметр --skip 1 не підтримується
-- Під час першого імпорту було 11 попереджень:
-- expected 5 columns but found 1 - filling the rest with NULL
-- Причина: CSV використовує крапку з комою, а SQLite очікував кому

--Task2
DELETE FROM staging_books;

.separator ";"
.import v1_raw_rows.csv staging_books

DELETE FROM staging_books WHERE title = 'title';

SELECT COUNT(*) AS imported_rows FROM staging_books;

--Task3
SELECT
    SUM(CASE WHEN title IS NULL OR TRIM(title) = '' THEN 1 ELSE 0 END) AS empty_title,
    SUM(CASE WHEN author IS NULL OR TRIM(author) = '' THEN 1 ELSE 0 END) AS empty_author,
    SUM(CASE WHEN publication_year IS NULL OR TRIM(publication_year) = '' THEN 1 ELSE 0 END) AS empty_year,
    SUM(CASE WHEN genre IS NULL OR TRIM(genre) = '' THEN 1 ELSE 0 END) AS empty_genre,
    SUM(CASE WHEN copies_count IS NULL OR TRIM(copies_count) = '' THEN 1 ELSE 0 END) AS empty_copies
FROM staging_books;

SELECT
    title,
    typeof(publication_year) AS year_type,
    typeof(copies_count) AS copies_type
FROM staging_books;

SELECT
    title,
    author,
    publication_year,
    genre,
    copies_count,
    COUNT(*) AS duplicate_count
FROM staging_books
GROUP BY title, author, publication_year, genre, copies_count
HAVING COUNT(*) > 1;

.schema books

--Task4
SELECT COUNT(*) AS books_before, MAX(id) AS max_id_before
FROM books;

INSERT INTO books (title, author, publication_year, genre, copies_count)
SELECT DISTINCT
    title,
    author,
    NULLIF(TRIM(publication_year), ''),
    genre,
    CAST(copies_count AS INTEGER)
FROM staging_books;

SELECT COUNT(*) AS books_after FROM books;

SELECT id, title, publication_year
FROM books
WHERE id > 16 AND publication_year IS NULL;

DROP TABLE staging_books;

--Task5
.headers on
.mode csv
.separator ","
.output books_export.csv

SELECT id, title, author, publication_year, genre, copies_count
FROM books
WHERE id > 16
ORDER BY id;

.output stdout