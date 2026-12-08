--Task1
SELECT COUNT(*) AS books_before
FROM books;

--Task2
CREATE TABLE books_staging (
    title TEXT,
    author TEXT,
    publication_year INTEGER,
    genre TEXT,
    copies_count INTEGER
);

.mode csv
.import v1_new_rows.csv books_staging
.mode column

SELECT * FROM books_staging;

--Task3
INSERT INTO books (title, author, publication_year, genre, copies_count)
SELECT title, author, publication_year, genre, copies_count
FROM books_staging;

DROP TABLE books_staging;

SELECT COUNT(*) AS books_after
FROM books;

--Task4
SELECT id, title, author, publication_year, genre, copies_count
FROM books
WHERE title IN (
    'Інтернат',
    'Століття Якова',
    'Соловейко',
    'Фелікс Австрія',
    'Танго смерті',
    'Музей покинутих секретів',
    'Оксамитові прописи',
    'Клавка'
)
ORDER BY id;

--Task5
--Прямий імпорт у таблицю books виконувався на окремій копії бази lab_work_16_direct_import.db.
--Під час імпорту виникла помилка: expected 6 columns but found 1.
--Також SQLite повідомила про datatype mismatch.