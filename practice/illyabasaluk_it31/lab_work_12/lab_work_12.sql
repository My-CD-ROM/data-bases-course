
-- Практична робота 12
-- Варіант 1. Бібліотека
-- Виконав: Ілля Басалик, ІТ-31

-- Завдання 1. Сортування за однією колонкою
SELECT *
FROM loans
ORDER BY loan_date DESC;

-- Завдання 2. Сортування за двома колонками
SELECT *
FROM loans
ORDER BY book_id ASC, loan_date DESC;

-- Завдання 3. Три найновіші видачі
SELECT *
FROM loans
ORDER BY loan_date DESC
LIMIT 3;

-- Завдання 4а. Унікальні жанри книг
SELECT DISTINCT genre
FROM books;

-- Завдання 4б. Видачі за діапазон дат
SELECT *
FROM loans
WHERE loan_date BETWEEN '2026-09-10' AND '2026-09-15'
ORDER BY loan_date ASC;

-- Завдання 5а. Пошук назв з великої літери К
SELECT title
FROM books
WHERE title LIKE 'К%';

-- Завдання 5б. Пошук назв з малої літери к
SELECT title
FROM books
WHERE title LIKE 'к%';

-- Порівняння кількості результатів LIKE
SELECT
    (SELECT COUNT(*) FROM books WHERE title LIKE 'К%') AS велика_К,
    (SELECT COUNT(*) FROM books WHERE title LIKE 'к%') AS мала_к;
