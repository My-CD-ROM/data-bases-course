CREATE TABLE books (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    publication_year INTEGER,
    genre TEXT,
    copies_count INTEGER NOT NULL DEFAULT 1,
    UNIQUE (title, author)
);

CREATE TABLE readers (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    last_name TEXT NOT NULL,
    first_name TEXT NOT NULL,
    email TEXT UNIQUE,
    registration_date TEXT NOT NULL
);

CREATE TABLE loans (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id INTEGER NOT NULL,
    reader_id INTEGER NOT NULL,
    loan_date TEXT NOT NULL,
    return_date TEXT,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE RESTRICT,
    FOREIGN KEY (reader_id) REFERENCES readers(id) ON DELETE CASCADE
);

SELECT setval(pg_get_serial_sequence('books', 'id'), (SELECT MAX(id) FROM books));
SELECT setval(pg_get_serial_sequence('readers', 'id'), (SELECT MAX(id) FROM readers));
SELECT setval(pg_get_serial_sequence('loans', 'id'), (SELECT MAX(id) FROM loans));

INSERT INTO books (title, author, publication_year, genre, copies_count)
VALUES ('Тестова книга', 'Тестовий автор', 2024, 'роман', 1);

SELECT id, title FROM books ORDER BY id DESC LIMIT 1;

SELECT COUNT(*) FROM books;
SELECT COUNT(*) FROM readers;
SELECT COUNT(*) FROM loans;

INSERT INTO loans (book_id, reader_id, loan_date, return_date)
VALUES (9999, 1, '2025-06-02', NULL);