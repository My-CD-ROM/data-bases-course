--Task1
EXPLAIN QUERY PLAN
SELECT *
FROM loans
WHERE reader_id = 1;

--Task2
CREATE INDEX idx_loans_reader
ON loans(reader_id);

EXPLAIN QUERY PLAN
SELECT *
FROM loans
WHERE reader_id = 1;

--Task3
EXPLAIN QUERY PLAN
SELECT *
FROM loans
WHERE reader_id = 1 AND loan_date = '2026-12-07';

CREATE INDEX idx_loans_reader_date
ON loans(reader_id, loan_date);

EXPLAIN QUERY PLAN
SELECT *
FROM loans
WHERE reader_id = 1 AND loan_date = '2026-12-07';

--Task4
EXPLAIN QUERY PLAN
SELECT *
FROM loans
ORDER BY loan_date;

CREATE INDEX idx_loans_date
ON loans(loan_date);

EXPLAIN QUERY PLAN
SELECT *
FROM loans
ORDER BY loan_date;

--Task5
DROP INDEX idx_loans_date;

EXPLAIN QUERY PLAN
SELECT *
FROM loans
ORDER BY loan_date;

SELECT name
FROM sqlite_master
WHERE type = 'index';