--Task1
CREATE OR REPLACE FUNCTION book_age(p_year INTEGER)
RETURNS INTEGER AS $$
BEGIN
    RETURN EXTRACT(YEAR FROM CURRENT_DATE)::INTEGER - p_year;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT
    title,
    publication_year,
    book_age(publication_year) AS age_years
FROM books
ORDER BY id;

--Task2
CREATE OR REPLACE FUNCTION copies_category(p_copies INTEGER)
RETURNS TEXT AS $$
BEGIN
    IF p_copies IS NULL THEN
        RETURN 'Невідомо';
    ELSIF p_copies <= 2 THEN
        RETURN 'Мало';
    ELSIF p_copies <= 4 THEN
        RETURN 'Середньо';
    ELSE
        RETURN 'Багато';
    END IF;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

SELECT
    title,
    copies_count,
    copies_category(copies_count) AS category
FROM books
ORDER BY id;

SELECT copies_category(2) AS value_2;
SELECT copies_category(3) AS value_3;
SELECT copies_category(4) AS value_4;
SELECT copies_category(5) AS value_5;
SELECT copies_category(NULL) AS value_null;

--Task3
CREATE OR REPLACE FUNCTION books_by_genre(p_genre TEXT)
RETURNS TABLE(
    id INTEGER,
    title TEXT,
    author TEXT,
    genre TEXT,
    publication_year INTEGER,
    copies_count INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        b.id,
        b.title::TEXT,
        b.author::TEXT,
        b.genre::TEXT,
        b.publication_year,
        b.copies_count
    FROM books b
    WHERE b.genre::TEXT = p_genre;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT *
FROM books_by_genre(
    (SELECT genre::TEXT FROM books ORDER BY id LIMIT 1)
);

SELECT
    b.id,
    b.title,
    b.author,
    b.genre,
    b.publication_year,
    b.copies_count
FROM books b
WHERE b.genre::TEXT = (
    SELECT genre::TEXT FROM books ORDER BY id LIMIT 1
);


--Task4
CREATE OR REPLACE FUNCTION test_commit()
RETURNS VOID AS $$
BEGIN
    COMMIT;
END;
$$ LANGUAGE plpgsql;

SELECT test_commit();

--Task5

SELECT
    title,
    copies_count,
    copies_category(copies_count) AS category
FROM books
WHERE copies_category(copies_count) = 'Багато'
ORDER BY id;

SELECT
    title,
    copies_count,
    CASE
        WHEN copies_count IS NULL THEN 'Невідомо'
        WHEN copies_count <= 2 THEN 'Мало'
        WHEN copies_count <= 4 THEN 'Середньо'
        ELSE 'Багато'
    END AS category
FROM books
WHERE
    CASE
        WHEN copies_count IS NULL THEN 'Невідомо'
        WHEN copies_count <= 2 THEN 'Мало'
        WHEN copies_count <= 4 THEN 'Середньо'
        ELSE 'Багато'
    END = 'Багато'
ORDER BY id;


--Task6
CREATE OR REPLACE FUNCTION books_genre_stats_wrong()
RETURNS TABLE(
    book_genre TEXT,
    book_count INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        b.genre::TEXT,
        COUNT(*)
    FROM books b
    GROUP BY b.genre;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM books_genre_stats_wrong();


--Виправлення 1

CREATE OR REPLACE FUNCTION books_genre_stats_integer()
RETURNS TABLE(
    book_genre TEXT,
    book_count INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        b.genre::TEXT,
        COUNT(*)::INTEGER
    FROM books b
    GROUP BY b.genre
    ORDER BY b.genre;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT * FROM books_genre_stats_integer();


--Виправлення 2

CREATE OR REPLACE FUNCTION books_genre_stats_bigint()
RETURNS TABLE(
    book_genre TEXT,
    book_count BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        b.genre::TEXT,
        COUNT(*)
    FROM books b
    GROUP BY b.genre
    ORDER BY b.genre;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT * FROM books_genre_stats_bigint();