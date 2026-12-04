CREATE OR REPLACE PROCEDURE lend_book(p_book_id INTEGER, p_reader_id INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_reader_id IS NULL THEN
        RAISE EXCEPTION 'Потрібні обидва id: книга % і читач %', p_book_id, p_reader_id;
    END IF;

    SELECT copies_count INTO v_copies
    FROM books
    WHERE id = p_book_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книги з id % не існує', p_book_id;
    END IF;

    IF v_copies <= 0 THEN
        RAISE EXCEPTION 'Немає вільних примірників книги % (copies_count = %)', p_book_id, v_copies;
    END IF;

    INSERT INTO loans (book_id, reader_id, loan_date)
    VALUES (p_book_id, p_reader_id, CURRENT_DATE);

    UPDATE books SET copies_count = copies_count - 1 WHERE id = p_book_id;

    RAISE NOTICE 'Видано книгу %, залишок %', p_book_id, v_copies - 1;
END;
$$;

SELECT id, title, copies_count FROM books WHERE id = 2;
SELECT COUNT(*) AS loans_cnt FROM loans;

CALL lend_book(2, 2);

SELECT id, title, copies_count FROM books WHERE id = 2;
SELECT COUNT(*) AS loans_cnt FROM loans;

CALL lend_book(99999, 2);

SELECT COUNT(*) AS loans_cnt FROM loans;
SELECT SUM(copies_count) AS copies_sum FROM books;

INSERT INTO books (title, author, copies_count) VALUES ('Тестова книга', 'Тест', 0);

DO $$
DECLARE
    v_id INTEGER;
BEGIN
    SELECT id INTO v_id FROM books WHERE title = 'Тестова книга';
    CALL lend_book(v_id, 2);
END;
$$;

SELECT COUNT(*) AS loans_cnt FROM loans;
SELECT SUM(copies_count) AS copies_sum FROM books;

DELETE FROM books WHERE title = 'Тестова книга';

CALL lend_book(2, 99999);

SELECT COUNT(*) AS loans_cnt FROM loans;
SELECT id, title, copies_count FROM books WHERE id = 2;

CREATE OR REPLACE PROCEDURE lend_book(p_book_id INTEGER, p_reader_id INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_reader_id IS NULL THEN
        RAISE EXCEPTION 'Потрібні обидва id: книга % і читач %', p_book_id, p_reader_id;
    END IF;

    SELECT copies_count INTO v_copies
    FROM books
    WHERE id = p_book_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книги з id % не існує', p_book_id;
    END IF;

    IF v_copies <= 0 THEN
        RAISE EXCEPTION 'Немає вільних примірників книги % (copies_count = %)', p_book_id, v_copies;
    END IF;

    BEGIN
        INSERT INTO loans (book_id, reader_id, loan_date)
        VALUES (p_book_id, p_reader_id, CURRENT_DATE);
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Читача з id % не існує', p_reader_id;
    END;

    UPDATE books SET copies_count = copies_count - 1 WHERE id = p_book_id;

    RAISE NOTICE 'Видано книгу %, залишок %', p_book_id, v_copies - 1;
END;
$$;

CALL lend_book(2, 99999);

SELECT COUNT(*) AS loans_cnt FROM loans;
SELECT id, title, copies_count FROM books WHERE id = 2;

CREATE TABLE books_backup AS
SELECT id, copies_count FROM books;

CREATE OR REPLACE PROCEDURE restock_books(p_add INTEGER, p_max INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_new INTEGER;
BEGIN
    FOR r IN SELECT id, copies_count FROM books ORDER BY id LOOP
        v_new := r.copies_count + p_add;
        IF v_new > p_max THEN
            RAISE EXCEPTION 'Книга %: кількість % перевищила б межу %', r.id, v_new, p_max;
        END IF;
        UPDATE books SET copies_count = v_new WHERE id = r.id;
        COMMIT;
    END LOOP;
END;
$$;

SELECT id, title, copies_count FROM books ORDER BY id;

CALL restock_books(1, 5);

SELECT id, title, copies_count FROM books ORDER BY id;

SELECT id, copies_count FROM books ORDER BY id LIMIT 3;

BEGIN;
CALL restock_books(1, 1000);
ROLLBACK;

SELECT id, copies_count FROM books ORDER BY id LIMIT 3;

CREATE OR REPLACE PROCEDURE lend_book(p_book_id INTEGER, p_reader_id INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_reader_id IS NULL THEN
        RAISE EXCEPTION 'Потрібні обидва id: книга % і читач %', p_book_id, p_reader_id;
    END IF;

    SELECT copies_count INTO v_copies
    FROM books
    WHERE id = p_book_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книги з id % не існує', p_book_id;
    END IF;

    IF v_copies <= 0 THEN
        RAISE EXCEPTION 'Немає вільних примірників книги % (copies_count = %)', p_book_id, v_copies;
    END IF;

    BEGIN
        INSERT INTO loans (book_id, reader_id, loan_date)
        VALUES (p_book_id, p_reader_id, CURRENT_DATE);
        COMMIT;
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Читача з id % не існує', p_reader_id;
    END;

    UPDATE books SET copies_count = copies_count - 1 WHERE id = p_book_id;

    RAISE NOTICE 'Видано книгу %, залишок %', p_book_id, v_copies - 1;
END;
$$;

CALL lend_book(2, 2);

CREATE OR REPLACE PROCEDURE lend_book(p_book_id INTEGER, p_reader_id INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_reader_id IS NULL THEN
        RAISE EXCEPTION 'Потрібні обидва id: книга % і читач %', p_book_id, p_reader_id;
    END IF;

    SELECT copies_count INTO v_copies
    FROM books
    WHERE id = p_book_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книги з id % не існує', p_book_id;
    END IF;

    IF v_copies <= 0 THEN
        RAISE EXCEPTION 'Немає вільних примірників книги % (copies_count = %)', p_book_id, v_copies;
    END IF;

    BEGIN
        INSERT INTO loans (book_id, reader_id, loan_date)
        VALUES (p_book_id, p_reader_id, CURRENT_DATE);
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Читача з id % не існує', p_reader_id;
    END;

    UPDATE books SET copies_count = copies_count - 1 WHERE id = p_book_id;

    RAISE NOTICE 'Видано книгу %, залишок %', p_book_id, v_copies - 1;
END;
$$;

CALL lend_book(2, 2);

UPDATE books b
SET copies_count = bb.copies_count
FROM books_backup bb
WHERE b.id = bb.id;

SELECT id, title, copies_count FROM books ORDER BY id;

CREATE OR REPLACE PROCEDURE restock_books(p_add INTEGER, p_max INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_new INTEGER;
BEGIN
    FOR r IN SELECT id, copies_count FROM books ORDER BY id LOOP
        v_new := r.copies_count + p_add;
        IF v_new > p_max THEN
            RAISE EXCEPTION 'Книга %: кількість % перевищила б межу %', r.id, v_new, p_max;
        END IF;
        UPDATE books SET copies_count = v_new WHERE id = r.id;
    END LOOP;
END;
$$;

CALL restock_books(1, 5);

SELECT id, title, copies_count FROM books ORDER BY id;

DROP TABLE books_backup;

