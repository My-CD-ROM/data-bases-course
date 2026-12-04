CREATE TABLE books (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(150) NOT NULL,
    publication_year INTEGER,
    genre VARCHAR(100),
    copies_count INTEGER DEFAULT 1 CHECK (copies_count >= 0),
    weekly_copy_days INTEGER,
    is_modern BOOLEAN,
    UNIQUE (title, author)
);

CREATE TABLE readers (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    phone VARCHAR(30) NOT NULL,
    address TEXT
);

CREATE TABLE loans (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id INTEGER NOT NULL
        REFERENCES books(id) ON DELETE RESTRICT,
    reader_id INTEGER NOT NULL
        REFERENCES readers(id) ON DELETE CASCADE,
    loan_date DATE NOT NULL,
    return_date DATE
);

INSERT INTO readers (id, name, phone, address)
OVERRIDING SYSTEM VALUE
VALUES (1, 'Unknown reader', 'Not specified', NULL);

SELECT 'books' AS table_name, COUNT(*) FROM books
UNION ALL
SELECT 'readers', COUNT(*) FROM readers
UNION ALL
SELECT 'loans', COUNT(*) FROM loans;

SELECT setval(
    pg_get_serial_sequence('books', 'id'),
    (SELECT MAX(id) FROM books)
);

SELECT setval(
    pg_get_serial_sequence('readers', 'id'),
    (SELECT MAX(id) FROM readers)
);

SELECT setval(
    pg_get_serial_sequence('loans', 'id'),
    (SELECT MAX(id) FROM loans)
);

INSERT INTO books (title, author, publication_year, genre, copies_count)
VALUES ('Test Book', 'Test Author', 2026, 'Test', 1);

SELECT id, title, author
FROM books
WHERE title = 'Test Book';

DELETE FROM books WHERE title = 'Test Book';