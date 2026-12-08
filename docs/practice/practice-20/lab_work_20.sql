--Task1
CREATE VIEW active_loans AS
SELECT id, book_id, reader_id, loan_date, return_date
FROM loans
WHERE return_date IS NULL;

SELECT * FROM active_loans ORDER BY id;
SELECT COUNT(*) FROM active_loans;

--Task2
SELECT COUNT(*) FROM active_loans;

INSERT INTO loans (book_id, reader_id, loan_date, return_date)
VALUES (1, 1, CURRENT_DATE, NULL);

SELECT * FROM active_loans ORDER BY id DESC LIMIT 1;
SELECT COUNT(*) FROM active_loans;

--Task3
DROP VIEW active_loans;

CREATE VIEW active_loans AS
SELECT id, book_id, reader_id, loan_date
FROM loans
WHERE return_date IS NULL;

INSERT INTO active_loans (book_id, reader_id, loan_date)
VALUES (2, 2, CURRENT_DATE);

SELECT * FROM active_loans ORDER BY id DESC LIMIT 1;
SELECT id, book_id, reader_id, loan_date, return_date
FROM loans WHERE id = 55;

--Task4
CREATE MATERIALIZED VIEW active_loans_materialized AS
SELECT id, book_id, reader_id, loan_date, return_date
FROM loans
WHERE return_date IS NULL;

SELECT COUNT(*) FROM active_loans_materialized;

INSERT INTO loans (book_id, reader_id, loan_date, return_date)
VALUES (3, 3, CURRENT_DATE, NULL);

SELECT COUNT(*) FROM active_loans;
SELECT COUNT(*) FROM active_loans_materialized;

REFRESH MATERIALIZED VIEW active_loans_materialized;
SELECT COUNT(*) FROM active_loans_materialized;

--Task5
CREATE OR REPLACE VIEW active_loans AS
SELECT id, book_id, reader_id, loan_date, return_date
FROM loans
WHERE return_date IS NULL;

SELECT * FROM active_loans ORDER BY id DESC LIMIT 3;

--Task6
CREATE VIEW loans_with_details AS
SELECT
    l.id,
    l.loan_date,
    l.return_date,
    b.title,
    r.last_name,
    r.first_name
FROM loans l
LEFT JOIN books b ON b.id = l.book_id
LEFT JOIN readers r ON r.id = l.reader_id;

--Очікувана помилка INSERT через JOIN-подання
INSERT INTO loans_with_details
    (loan_date, return_date, title, last_name, first_name)
VALUES
    (CURRENT_DATE, NULL, 'Тестова книга', 'Тест', 'Тест');

CREATE OR REPLACE VIEW active_loans AS
SELECT id, book_id, reader_id, loan_date, return_date
FROM loans
WHERE return_date IS NULL
WITH CHECK OPTION;

INSERT INTO active_loans (book_id, reader_id, loan_date, return_date)
VALUES (1, 1, CURRENT_DATE, NULL);

INSERT INTO active_loans (book_id, reader_id, loan_date, return_date)
VALUES (2, 2, CURRENT_DATE, CURRENT_DATE);

SELECT COUNT(*) FROM active_loans;

