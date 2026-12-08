--Task1
SELECT
    id,
    book_id,
    reader_id,
    loan_date,
    return_date
FROM loans
ORDER BY loan_date DESC;

--Task2
SELECT
    loans.id,
    readers.last_name,
    readers.first_name,
    loans.loan_date,
    loans.return_date
FROM loans
LEFT JOIN readers ON loans.reader_id = readers.id
ORDER BY loans.reader_id ASC, loans.loan_date DESC;

--Task3
SELECT
    id,
    book_id,
    reader_id,
    loan_date,
    return_date
FROM loans
ORDER BY loan_date DESC, id DESC
LIMIT 3;

--Task 4a
SELECT DISTINCT genre
FROM books_old
WHERE title IS NOT NULL
  AND TRIM(title) <> ''
  AND genre IS NOT NULL
  AND genre <> 'Тест'
ORDER BY genre;

SELECT COUNT(DISTINCT genre) AS unique_genres_count
FROM books_old
WHERE title IS NOT NULL
  AND TRIM(title) <> ''
  AND genre IS NOT NULL
  AND genre <> 'Тест';

--Task4b
SELECT
    id,
    book_id,
    reader_id,
    loan_date,
    return_date
FROM loans
WHERE loan_date BETWEEN '2024-02-01' AND '2024-03-31'
ORDER BY loan_date;

--Task5
SELECT
    id,
    last_name,
    first_name
FROM readers
WHERE last_name LIKE 'Іва%'
ORDER BY id;

SELECT
    id,
    last_name,
    first_name
FROM readers
WHERE last_name LIKE 'іва%'
ORDER BY id;

SELECT
    'Іва%' AS pattern,
    COUNT(*) AS found_count
FROM readers
WHERE last_name LIKE 'Іва%'

UNION ALL

SELECT
    'іва%' AS pattern,
    COUNT(*) AS found_count
FROM readers
WHERE last_name LIKE 'іва%';