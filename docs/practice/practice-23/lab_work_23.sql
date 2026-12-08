--Task1
CREATE OR REPLACE PROCEDURE issue_book_loan_v23(
    p_book_id INTEGER,
    p_reader_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_book_id <= 0 THEN
        RAISE EXCEPTION 'Некоректний ID книги';
    END IF;

    IF p_reader_id IS NULL OR p_reader_id <= 0 THEN
        RAISE EXCEPTION 'Некоректний ID читача';
    END IF;

    SELECT copies_count
    INTO v_copies
    FROM books
    WHERE id = p_book_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книгу з ID % не знайдено', p_book_id;
    END IF;

    IF v_copies <= 1 THEN
        RAISE EXCEPTION 'Недостатньо примірників книги з ID %', p_book_id;
    END IF;

    INSERT INTO loans (book_id, reader_id, loan_date, return_date)
    VALUES (p_book_id, p_reader_id, CURRENT_DATE, NULL);

    UPDATE books
    SET copies_count = copies_count - 1
    WHERE id = p_book_id;

    RAISE NOTICE 'Книгу ID % видано читачу ID %. Залишилося примірників: %',
        p_book_id, p_reader_id, v_copies - 1;
END;
$$;

CALL issue_book_loan_v23(2, 1);
SELECT id, copies_count FROM books WHERE id = 2;
SELECT COUNT(*) AS loans_count FROM loans;

CALL issue_book_loan_v23(2, 1);
SELECT id, copies_count FROM books WHERE id = 2;
SELECT COUNT(*) AS loans_count FROM loans;

CALL issue_book_loan_v23(999999, 1);
SELECT id, copies_count FROM books WHERE id = 2;
SELECT COUNT(*) AS loans_count FROM loans;

--Task2
CREATE OR REPLACE PROCEDURE issue_book_loan_v23(
    p_book_id INTEGER,
    p_reader_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_book_id <= 0 THEN
        RAISE EXCEPTION 'Некоректний ID книги';
    END IF;

    IF p_reader_id IS NULL OR p_reader_id <= 0 THEN
        RAISE EXCEPTION 'Некоректний ID читача';
    END IF;

    SELECT copies_count
    INTO v_copies
    FROM books
    WHERE id = p_book_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книгу з ID % не знайдено', p_book_id;
    END IF;

    IF v_copies <= 1 THEN
        RAISE EXCEPTION 'Недостатньо примірників книги з ID %', p_book_id;
    END IF;

    BEGIN
        INSERT INTO loans (book_id, reader_id, loan_date, return_date)
        VALUES (p_book_id, p_reader_id, CURRENT_DATE, NULL);
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Читача з ID % не знайдено', p_reader_id;
    END;

    UPDATE books
    SET copies_count = copies_count - 1
    WHERE id = p_book_id;

    RAISE NOTICE 'Книгу ID % видано читачу ID %. Залишилося примірників: %',
        p_book_id, p_reader_id, v_copies - 1;
END;
$$;

CALL issue_book_loan_v23(3, 999999);
SELECT id, copies_count FROM books WHERE id = 3;
SELECT COUNT(*) AS loans_count FROM loans;

--Task3
SELECT id, title, copies_count
FROM books
ORDER BY id;

CREATE OR REPLACE PROCEDURE increase_book_copies_v23(
    p_increment INTEGER,
    p_max INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_new INTEGER;
BEGIN
    IF p_increment IS NULL OR p_increment <= 0 THEN
        RAISE EXCEPTION 'Значення збільшення має бути більшим за 0';
    END IF;

    IF p_max IS NULL OR p_max <= 0 THEN
        RAISE EXCEPTION 'Максимальна межа має бути більшою за 0';
    END IF;

    FOR r IN
        SELECT id, copies_count
        FROM books
        ORDER BY id
    LOOP
        v_new := r.copies_count + p_increment;

        IF v_new > p_max THEN
            RAISE EXCEPTION
                'Для книги з ID % нова кількість % перевищує межу %',
                r.id, v_new, p_max;
        END IF;

        UPDATE books
        SET copies_count = v_new
        WHERE id = r.id;

        COMMIT;
    END LOOP;
END;
$$;

CALL increase_book_copies_v23(2, 7);

SELECT id, title, copies_count
FROM books
ORDER BY id;

--Task4
BEGIN;
CALL increase_book_copies_v23(1, 1000);
ROLLBACK;

SELECT id, title, copies_count
FROM books
ORDER BY id;

CREATE OR REPLACE PROCEDURE issue_book_loan_v23(
    p_book_id INTEGER,
    p_reader_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    SELECT copies_count
    INTO v_copies
    FROM books
    WHERE id = p_book_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книгу з ID % не знайдено', p_book_id;
    END IF;

    IF v_copies <= 1 THEN
        RAISE EXCEPTION 'Недостатньо примірників книги з ID %', p_book_id;
    END IF;

    BEGIN
        INSERT INTO loans (book_id, reader_id, loan_date, return_date)
        VALUES (p_book_id, p_reader_id, CURRENT_DATE, NULL);

        COMMIT;
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Читача з ID % не знайдено', p_reader_id;
    END;

    UPDATE books
    SET copies_count = copies_count - 1
    WHERE id = p_book_id;
END;
$$;

CALL issue_book_loan_v23(3, 1);

CREATE OR REPLACE PROCEDURE issue_book_loan_v23(
    p_book_id INTEGER,
    p_reader_id INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copies INTEGER;
BEGIN
    IF p_book_id IS NULL OR p_book_id <= 0 THEN
        RAISE EXCEPTION 'Некоректний ID книги';
    END IF;

    IF p_reader_id IS NULL OR p_reader_id <= 0 THEN
        RAISE EXCEPTION 'Некоректний ID читача';
    END IF;

    SELECT copies_count
    INTO v_copies
    FROM books
    WHERE id = p_book_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Книгу з ID % не знайдено', p_book_id;
    END IF;

    IF v_copies <= 1 THEN
        RAISE EXCEPTION 'Недостатньо примірників книги з ID %', p_book_id;
    END IF;

    BEGIN
        INSERT INTO loans (book_id, reader_id, loan_date, return_date)
        VALUES (p_book_id, p_reader_id, CURRENT_DATE, NULL);
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE EXCEPTION 'Читача з ID % не знайдено', p_reader_id;
    END;

    UPDATE books
    SET copies_count = copies_count - 1
    WHERE id = p_book_id;

    RAISE NOTICE 'Книгу ID % видано читачу ID %. Залишилося примірників: %',
        p_book_id, p_reader_id, v_copies - 1;
END;
$$;

SELECT id, copies_count FROM books WHERE id = 3;
SELECT COUNT(*) AS loans_count FROM loans;

--Task5
UPDATE books
SET copies_count = CASE id
    WHEN 1 THEN 1
    WHEN 2 THEN 1
    WHEN 3 THEN 3
    WHEN 4 THEN 2
    WHEN 5 THEN 4
    WHEN 6 THEN 6
    WHEN 7 THEN 3
    WHEN 8 THEN 2
    WHEN 9 THEN 3
    WHEN 10 THEN 2
    WHEN 11 THEN 1
    WHEN 12 THEN 3
END
WHERE id BETWEEN 1 AND 12;

SELECT id, title, copies_count
FROM books
ORDER BY id;

CREATE OR REPLACE PROCEDURE increase_book_copies_v23(
    p_increment INTEGER,
    p_max INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_new INTEGER;
BEGIN
    IF p_increment IS NULL OR p_increment <= 0 THEN
        RAISE EXCEPTION 'Значення збільшення має бути більшим за 0';
    END IF;

    IF p_max IS NULL OR p_max <= 0 THEN
        RAISE EXCEPTION 'Максимальна межа має бути більшою за 0';
    END IF;

    FOR r IN
        SELECT id, copies_count
        FROM books
        ORDER BY id
    LOOP
        v_new := r.copies_count + p_increment;

        IF v_new > p_max THEN
            RAISE EXCEPTION
                'Для книги з ID % нова кількість % перевищує межу %',
                r.id, v_new, p_max;
        END IF;

        UPDATE books
        SET copies_count = v_new
        WHERE id = r.id;
    END LOOP;
END;
$$;

CALL increase_book_copies_v23(2, 7);

SELECT id, title, copies_count
FROM books
ORDER BY id;
