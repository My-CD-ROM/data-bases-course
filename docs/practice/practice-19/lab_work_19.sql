--Task1
--CREATE DATABASE library_db;

--Task2
CREATE TABLE books (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title TEXT NOT NULL,
    author TEXT,
    genre TEXT,
    publication_year INTEGER,
    copies_count INTEGER NOT NULL DEFAULT 1 CHECK (copies_count > 0),
    copies_for_two_branches INTEGER GENERATED ALWAYS AS (copies_count * 2) STORED
);

CREATE TABLE readers (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    last_name TEXT NOT NULL,
    first_name TEXT NOT NULL,
    email TEXT,
    registration_date DATE
);

CREATE TABLE loans (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id INTEGER NOT NULL,
    reader_id INTEGER,
    loan_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE RESTRICT,
    FOREIGN KEY (reader_id) REFERENCES readers(id) ON DELETE SET NULL
);

CREATE INDEX idx_loans_reader ON loans(reader_id);
CREATE INDEX idx_loans_reader_date ON loans(reader_id, loan_date);

--Task3
\copy books(id, title, author, genre, publication_year, copies_count) FROM '/home/vlllllladas/Desktop/Database/Naumchuk_Vladyslava_IT-31/docs/practice/practice-19/books.csv' WITH (FORMAT csv, HEADER true);

\copy readers(id, last_name, first_name, email, registration_date) FROM '/home/vlllllladas/Desktop/Database/Naumchuk_Vladyslava_IT-31/docs/practice/practice-19/readers.csv' WITH (FORMAT csv, HEADER true);

\copy loans(id, book_id, reader_id, loan_date, return_date) FROM '/home/vlllllladas/Desktop/Database/Naumchuk_Vladyslava_IT-31/docs/practice/practice-19/loans.csv' WITH (FORMAT csv, HEADER true);

--Task4
SELECT setval(pg_get_serial_sequence('books', 'id'), (SELECT MAX(id) FROM books));
SELECT setval(pg_get_serial_sequence('readers', 'id'), (SELECT MAX(id) FROM readers));
SELECT setval(pg_get_serial_sequence('loans', 'id'), (SELECT MAX(id) FROM loans));

INSERT INTO books (title, author, genre, publication_year, copies_count)
VALUES ('Тестова книга PostgreSQL', 'Автор тесту', 'Тест PostgreSQL', 2026, 1)
RETURNING id;

INSERT INTO readers (last_name, first_name, email, registration_date)
VALUES ('Тест', 'PostgreSQL', 'pg-test@example.com', CURRENT_DATE)
RETURNING id;

INSERT INTO loans (book_id, reader_id, loan_date)
VALUES (26, 50, CURRENT_DATE)
RETURNING id;

--Task5
SELECT 'books' AS table_name, COUNT(*) AS row_count FROM books
UNION ALL
SELECT 'readers', COUNT(*) FROM readers
UNION ALL
SELECT 'loans', COUNT(*) FROM loans;
