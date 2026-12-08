--Task1

CREATE OR REPLACE PROCEDURE register_book_loan(
    p_book_id INTEGER,
    p_reader_id INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO loans (book_id, reader_id, loan_date, return_date)
    VALUES (p_book_id, p_reader_id, CURRENT_DATE, NULL);

    UPDATE books
    SET copies_count = copies_count - 1
    WHERE id = p_book_id;
END;
$$;

SELECT id, title, copies_count
FROM books
WHERE id = 2;

SELECT *
FROM loans
WHERE id = (SELECT MAX(id) FROM loans);

CALL register_book_loan(2, 1);

SELECT id, title, copies_count
FROM books
WHERE id = 2;

SELECT *
FROM loans
WHERE id = (SELECT MAX(id) FROM loans);


--Task2

SELECT register_book_loan(2, 1);

CALL register_book_loan(2);


--Task3

CREATE OR REPLACE PROCEDURE register_book_loan(
    p_book_id INTEGER,
    p_reader_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_book_id <= 0 THEN
        RAISE EXCEPTION 'Некоректний ID книги: %', p_book_id;
    END IF;

    IF p_reader_id IS NULL OR p_reader_id <= 0 THEN
        RAISE EXCEPTION 'Некоректний ID читача: %', p_reader_id;
    END IF;

    SELECT copies_count
    INTO v_copies
    FROM books
    WHERE id = p_book_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книгу з ID % не знайдено', p_book_id;
    END IF;

    IF v_copies IS NULL OR v_copies <= 0 THEN
        RAISE EXCEPTION 'Немає доступних примірників книги з ID %', p_book_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM readers
        WHERE id = p_reader_id
    ) THEN
        RAISE EXCEPTION 'Читача з ID % не знайдено', p_reader_id;
    END IF;

    INSERT INTO loans (book_id, reader_id, loan_date, return_date)
    VALUES (p_book_id, p_reader_id, CURRENT_DATE, NULL);

    UPDATE books
    SET copies_count = copies_count - 1
    WHERE id = p_book_id;
END;
$$;

CALL register_book_loan(2, 1);

SELECT id, title, copies_count
FROM books
WHERE id = 2;

SELECT *
FROM loans
WHERE id = (SELECT MAX(id) FROM loans);

SELECT COUNT(*) AS loans_before_error
FROM loans
WHERE book_id = 2;

SELECT id, title, copies_count
FROM books
WHERE id = 2;

CALL register_book_loan(999999, 1);

SELECT COUNT(*) AS loans_after_error
FROM loans
WHERE book_id = 2;

SELECT id, title, copies_count
FROM books
WHERE id = 2;


--Task4

CREATE OR REPLACE PROCEDURE register_book_loan_ret(
    p_book_id INTEGER,
    p_reader_id INTEGER,
    OUT p_loan_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_book_id <= 0 THEN
        RAISE EXCEPTION 'Некоректний ID книги: %', p_book_id;
    END IF;

    IF p_reader_id IS NULL OR p_reader_id <= 0 THEN
        RAISE EXCEPTION 'Некоректний ID читача: %', p_reader_id;
    END IF;

    SELECT copies_count
    INTO v_copies
    FROM books
    WHERE id = p_book_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книгу з ID % не знайдено', p_book_id;
    END IF;

    IF v_copies IS NULL OR v_copies <= 0 THEN
        RAISE EXCEPTION 'Немає доступних примірників книги з ID %', p_book_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM readers
        WHERE id = p_reader_id
    ) THEN
        RAISE EXCEPTION 'Читача з ID % не знайдено', p_reader_id;
    END IF;

    INSERT INTO loans (book_id, reader_id, loan_date, return_date)
    VALUES (p_book_id, p_reader_id, CURRENT_DATE, NULL)
    RETURNING id INTO p_loan_id;

    UPDATE books
    SET copies_count = copies_count - 1
    WHERE id = p_book_id;
END;
$$;

CALL register_book_loan_ret(2, 1, NULL);

SELECT MAX(id) AS max_loan_id
FROM loans;

SELECT *
FROM loans
WHERE id = (SELECT MAX(id) FROM loans);


