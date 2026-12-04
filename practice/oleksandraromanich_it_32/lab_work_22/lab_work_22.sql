CREATE OR REPLACE PROCEDURE issue_book(p_book_id INTEGER, p_reader_id INTEGER)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO loans (book_id, reader_id, loan_date)
    VALUES (p_book_id, p_reader_id, CURRENT_DATE);

    UPDATE books SET copies_count = copies_count - 1 WHERE id = p_book_id;
END;
$$;

SELECT id, title, copies_count FROM books WHERE id = 2;
SELECT COUNT(*) AS loans_before FROM loans;

CALL issue_book(2, 1);

SELECT id, title, copies_count FROM books WHERE id = 2;
SELECT COUNT(*) AS loans_after FROM loans;
SELECT * FROM loans ORDER BY id DESC LIMIT 1;

SELECT issue_book(2, 1);

CALL issue_book(2);

CREATE OR REPLACE PROCEDURE issue_book(p_book_id INTEGER, p_reader_id INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_reader_id IS NULL THEN
        RAISE EXCEPTION 'Потрібні обидва id: книга % і читач %', p_book_id, p_reader_id;
    END IF;

    SELECT copies_count INTO v_copies FROM books WHERE id = p_book_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книги з id % не існує', p_book_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM readers WHERE id = p_reader_id) THEN
        RAISE EXCEPTION 'Читача з id % не існує', p_reader_id;
    END IF;

    IF v_copies <= 0 THEN
        RAISE EXCEPTION 'Немає вільних примірників книги % (copies_count = %)', p_book_id, v_copies;
    END IF;

    INSERT INTO loans (book_id, reader_id, loan_date)
    VALUES (p_book_id, p_reader_id, CURRENT_DATE);

    UPDATE books SET copies_count = copies_count - 1 WHERE id = p_book_id;
END;
$$;

SELECT id, title, copies_count FROM books WHERE id = 2;
CALL issue_book(2, 1);
SELECT id, title, copies_count FROM books WHERE id = 2;

SELECT (SELECT COUNT(*) FROM loans) AS loans_cnt,
       (SELECT SUM(copies_count) FROM books) AS copies_sum;

CALL issue_book(9999, 1);
CALL issue_book(2, NULL);

INSERT INTO books (title, author, copies_count) VALUES ('Тестова книга', 'Тест', 0);

DO $$
DECLARE
    v_id INTEGER;
BEGIN
    SELECT id INTO v_id FROM books WHERE title = 'Тестова книга';
    CALL issue_book(v_id, 1);
END;
$$;

SELECT (SELECT COUNT(*) FROM loans) AS loans_cnt,
       (SELECT SUM(copies_count) FROM books) AS copies_sum;

DELETE FROM books WHERE title = 'Тестова книга';

CREATE OR REPLACE PROCEDURE issue_book_ret(
    p_book_id   INTEGER,
    p_reader_id INTEGER,
    OUT p_loan_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_reader_id IS NULL THEN
        RAISE EXCEPTION 'Потрібні обидва id: книга % і читач %', p_book_id, p_reader_id;
    END IF;

    SELECT copies_count INTO v_copies FROM books WHERE id = p_book_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книги з id % не існує', p_book_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM readers WHERE id = p_reader_id) THEN
        RAISE EXCEPTION 'Читача з id % не існує', p_reader_id;
    END IF;

    IF v_copies <= 0 THEN
        RAISE EXCEPTION 'Немає вільних примірників книги % (copies_count = %)', p_book_id, v_copies;
    END IF;

    INSERT INTO loans (book_id, reader_id, loan_date)
    VALUES (p_book_id, p_reader_id, CURRENT_DATE)
    RETURNING id INTO p_loan_id;

    UPDATE books SET copies_count = copies_count - 1 WHERE id = p_book_id;
END;
$$;

CALL issue_book_ret(2, 1, NULL);

SELECT MAX(id) AS max_loan_id FROM loans;

SELECT proname,
       pg_get_function_arguments(oid) AS arguments,
       prokind
FROM pg_proc
WHERE proname IN ('issue_book', 'issue_book_ret');

