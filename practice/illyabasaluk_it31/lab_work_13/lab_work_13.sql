
-- Практична робота 13
-- Варіант 1. Бібліотека
-- Виконав: Ілля Басалик, ІТ-31

-- Завдання 1. printf() для кількості примірників
SELECT
    title,
    copies_count AS звичайне_значення,
    printf('%d прим.', copies_count) AS форматоване_значення
FROM books;

-- Завдання 2. printf() з вирівнюванням
SELECT
    title,
    copies_count,
    printf('%05d', copies_count) AS вирівняне_значення
FROM books;

-- Завдання 3. Зсув дати на 14 днів
SELECT
    id,
    book_id,
    loan_date,
    date(loan_date, '+14 days') AS expected_return_date
FROM loans;

-- Завдання 4. Групування видач за роком
SELECT
    strftime('%Y', loan_date) AS рік,
    COUNT(*) AS кількість_видач
FROM loans
GROUP BY strftime('%Y', loan_date)
ORDER BY рік;

-- Завдання 5. Перевірка некоректної дати
SELECT
    'not-a-date' AS вхідне_значення,
    date('not-a-date') AS результат_date,
    strftime('%Y', 'not-a-date') AS результат_strftime;
