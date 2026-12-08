--Task1
SELECT
    title,
    copies_count,
    printf('%d прим.', copies_count) AS formatted_copies
FROM books;

--Task2
SELECT
    title,
    copies_count,
    printf('%5d', copies_count) AS aligned_copies
FROM books;

--Task3
SELECT
    id,
    loan_date,
    date(loan_date, '+14 days') AS expected_return_date
FROM loans
ORDER BY id;

--Task4
SELECT
    strftime('%Y-%m', loan_date) AS year_month,
    COUNT(*) AS loans_count
FROM loans
GROUP BY year_month
ORDER BY year_month;

--Task5
SELECT
    strftime('%Y', 'not-a-date') AS invalid_year;

SELECT
    strftime('%Y', 'not-a-date') IS NULL AS is_null;