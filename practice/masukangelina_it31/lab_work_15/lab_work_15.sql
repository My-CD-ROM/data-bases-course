
-- Практична робота №15
-- Створення індексів та аналіз ефективності запитів
-- База даних: бібліотека

-- ==========================================
-- Завдання 1. EXPLAIN QUERY PLAN до індексу
-- ==========================================

EXPLAIN QUERY PLAN
SELECT *
FROM loans
WHERE book_id = 1;

-- Результат:
-- SCAN loans


-- ==========================================
-- Завдання 2. Створення індексу
-- ==========================================

CREATE INDEX idx_loans_book
ON loans(book_id);

EXPLAIN QUERY PLAN
SELECT *
FROM loans
WHERE book_id = 1;

-- Результат:
-- SEARCH loans USING INDEX idx_loans_book (book_id=?)


-- ==========================================
-- Завдання 3. Композитний індекс
-- ==========================================

CREATE INDEX idx_loans_book_reader
ON loans(book_id, reader_id);

EXPLAIN QUERY PLAN
SELECT *
FROM loans
WHERE book_id = 1 AND reader_id = 1;

-- Результат:
-- SEARCH loans USING INDEX idx_loans_book_reader
-- (book_id=? AND reader_id=?)


-- ==========================================
-- Завдання 4. Індекс для ORDER BY
-- ==========================================

CREATE INDEX idx_loans_date
ON loans(loan_date);

EXPLAIN QUERY PLAN
SELECT *
FROM loans
ORDER BY loan_date;

-- Результат:
-- SCAN loans USING INDEX idx_loans_date


-- ==========================================
-- Завдання 5. Видалення індексу
-- ==========================================

DROP INDEX idx_loans_book;

EXPLAIN QUERY PLAN
SELECT *
FROM loans
WHERE book_id = 1;

-- Результат:
-- SEARCH loans USING INDEX idx_loans_book_reader (book_id=?)


-- Перевірка видалення індексу

SELECT name
FROM sqlite_master
WHERE type = 'index'
AND name = 'idx_loans_book';

-- Результат: 0 rows returned
