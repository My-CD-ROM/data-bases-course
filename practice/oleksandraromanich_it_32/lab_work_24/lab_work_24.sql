CREATE TABLE books_log (
    id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id    INTEGER,
    action     TEXT,
    old_copies INTEGER,
    new_copies INTEGER,
    logged_at  TIMESTAMP DEFAULT now()
);

CREATE OR REPLACE FUNCTION log_copies_change() RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO books_log (book_id, action, old_copies, new_copies)
        VALUES (NEW.id, 'INSERT', NULL, NEW.copies_count);
    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.copies_count IS DISTINCT FROM NEW.copies_count THEN
            INSERT INTO books_log (book_id, action, old_copies, new_copies)
            VALUES (NEW.id, 'UPDATE', OLD.copies_count, NEW.copies_count);
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_copies
AFTER INSERT OR UPDATE ON books
FOR EACH ROW
EXECUTE FUNCTION log_copies_change();

SELECT COUNT(*) AS log_before FROM books_log;

INSERT INTO books (title, author, publication_year, genre, copies_count)
VALUES ('Тригер-тест', 'Автор Тестовий', 2020, 'тест', 3);

UPDATE books SET copies_count = 7 WHERE title = 'Тригер-тест';

SELECT * FROM books_log ORDER BY id;

UPDATE books SET genre = 'тестовий жанр' WHERE title = 'Тригер-тест';
SELECT COUNT(*) AS log_after_other_column FROM books_log;

CREATE OR REPLACE FUNCTION check_book_data() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.copies_count < 0 THEN
        RAISE EXCEPTION 'Кількість примірників не може бути від''ємною: %', NEW.copies_count;
    END IF;

    IF NEW.publication_year > EXTRACT(YEAR FROM CURRENT_DATE) THEN
        RAISE EXCEPTION 'Рік видання % пізніший за поточний', NEW.publication_year;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_book
BEFORE INSERT OR UPDATE ON books
FOR EACH ROW
EXECUTE FUNCTION check_book_data();

SELECT id, title, copies_count FROM books WHERE title = 'Тригер-тест';

UPDATE books SET copies_count = -5 WHERE title = 'Тригер-тест';

SELECT id, title, copies_count FROM books WHERE title = 'Тригер-тест';

INSERT INTO books (title, author, publication_year, genre, copies_count)
VALUES ('Книга з майбутнього', 'Автор', 2100, 'тест', 1);

SELECT COUNT(*) AS rows_found FROM books WHERE title = 'Книга з майбутнього';

SELECT COUNT(*) AS log_before FROM books_log;

UPDATE books SET copies_count = 10 WHERE title = 'Тригер-тест';

UPDATE books SET copies_count = -1 WHERE title = 'Тригер-тест';

SELECT COUNT(*) AS log_after FROM books_log;
SELECT id, title, copies_count FROM books WHERE title = 'Тригер-тест';
SELECT * FROM books_log ORDER BY id;

DELETE FROM books WHERE title = 'Тригер-тест';

