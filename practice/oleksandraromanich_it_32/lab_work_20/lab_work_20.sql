CREATE VIEW books_available AS
SELECT id, title, author, copies_count
FROM books
WHERE copies_count > 0;

SELECT * FROM books_available;

SELECT COUNT(*) AS cnt_before FROM books_available;

INSERT INTO books (title, author, publication_year, genre, copies_count)
VALUES ('Чорна рада', 'Пантелеймон Куліш', 1857, 'роман', 3);

SELECT COUNT(*) AS cnt_after FROM books_available;

SELECT * FROM books_available WHERE title = 'Чорна рада';

INSERT INTO books_available (title, author, copies_count)
VALUES ('Вершники', 'Юрій Яновський', 2);

SELECT id, title, author, publication_year, genre, copies_count
FROM books
WHERE title = 'Вершники';

SELECT column_name, is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'books';

CREATE MATERIALIZED VIEW books_available_mat AS
SELECT id, title, author, copies_count
FROM books
WHERE copies_count > 0;

SELECT (SELECT COUNT(*) FROM books_available)     AS view_cnt,
       (SELECT COUNT(*) FROM books_available_mat) AS mat_cnt;

INSERT INTO books (title, author, publication_year, genre, copies_count)
VALUES ('Тигролови', 'Іван Багряний', 1944, 'роман', 2);

CREATE OR REPLACE VIEW books_available AS
SELECT id, title, author, copies_count, genre
FROM books
WHERE copies_count > 0;

SELECT * FROM books_available ORDER BY id;

CREATE VIEW loans_details AS
SELECT l.id, b.title, r.last_name, l.loan_date, l.return_date
FROM loans l
JOIN books   b ON b.id = l.book_id
JOIN readers r ON r.id = l.reader_id;
INSERT INTO loans_details (title, last_name, loan_date)
VALUES ('Кобзар', 'Мороз', CURRENT_DATE);

CREATE OR REPLACE VIEW books_available AS
SELECT id, title, author, copies_count, genre
FROM books
WHERE copies_count > 0
WITH CHECK OPTION;

INSERT INTO books_available (title, author, copies_count, genre)
VALUES ('Intermezzo (нове видання)', 'Михайло Коцюбинський', 2, 'новела');

INSERT INTO books_available (title, author, copies_count, genre)
VALUES ('Книга без примірників', 'Невідомий автор', 0, 'інше');

SELECT id, title, copies_count
FROM books
WHERE title IN ('Intermezzo (нове видання)', 'Книга без примірників');

