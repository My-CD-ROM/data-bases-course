CREATE OR REPLACE FUNCTION book_age(p_year INTEGER)
RETURNS INTEGER AS $$
BEGIN
    RETURN EXTRACT(YEAR FROM CURRENT_DATE)::INTEGER - p_year;
END;
$$ LANGUAGE plpgsql;

SELECT id, title, publication_year, book_age(publication_year) AS age_years
FROM books
ORDER BY id;

CREATE OR REPLACE FUNCTION book_era(p_year INTEGER)
RETURNS TEXT AS $$
BEGIN
    IF p_year IS NULL THEN
        RETURN 'невідомо';
    ELSIF p_year < 1900 THEN
        RETURN 'класика';
    ELSIF p_year < 2000 THEN
        RETURN 'ХХ століття';
    ELSE
        RETURN 'сучасна';
    END IF;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

SELECT title, publication_year, book_era(publication_year) AS era
FROM books
ORDER BY publication_year;

SELECT book_era(1899) AS y1899,    
       book_era(1900) AS y1900,   
       book_era(1999) AS y1999,   
       book_era(2000) AS y2000,   
       book_era(NULL) AS y_null; 

CREATE OR REPLACE FUNCTION books_by_genre(p_genre TEXT)
RETURNS TABLE(id INTEGER, title TEXT, author TEXT, copies_count INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT b.id, b.title, b.author, b.copies_count
    FROM books b
    WHERE b.genre = p_genre;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM books_by_genre('роман');

SELECT * FROM books_by_genre('роман')
EXCEPT
SELECT id, title, author, copies_count FROM books WHERE genre = 'роман';

SELECT id, title, author, copies_count FROM books WHERE genre = 'роман'
EXCEPT
SELECT * FROM books_by_genre('роман');

CREATE OR REPLACE FUNCTION bad_commit()
RETURNS VOID AS $$
BEGIN
    UPDATE books SET copies_count = copies_count WHERE id = 1;
    COMMIT;
END;
$$ LANGUAGE plpgsql;

SELECT bad_commit(); 


SELECT id, title, publication_year
FROM books
WHERE book_era(publication_year) = 'класика';

SELECT id, title, publication_year
FROM books
WHERE CASE
          WHEN publication_year IS NULL THEN 'невідомо'
          WHEN publication_year < 1900  THEN 'класика'
          WHEN publication_year < 2000  THEN 'ХХ століття'
          ELSE 'сучасна'
      END = 'класика';

CREATE INDEX idx_books_era ON books (book_era(publication_year));

SET enable_seqscan = off;
EXPLAIN SELECT id, title FROM books WHERE book_era(publication_year) = 'класика';
RESET enable_seqscan;

CREATE OR REPLACE FUNCTION genre_summary()
RETURNS TABLE(genre_name TEXT, books_cnt INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT b.genre, COUNT(*)
    FROM books b
    GROUP BY b.genre;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM genre_summary();

CREATE OR REPLACE FUNCTION genre_summary()
RETURNS TABLE(genre_name TEXT, books_cnt INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT b.genre, COUNT(*)::INTEGER
    FROM books b
    GROUP BY b.genre;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM genre_summary() ORDER BY books_cnt DESC;

DROP FUNCTION genre_summary();

CREATE FUNCTION genre_summary()
RETURNS TABLE(genre_name TEXT, books_cnt BIGINT) AS $$
BEGIN
    RETURN QUERY
    SELECT b.genre, COUNT(*)
    FROM books b
    GROUP BY b.genre;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM genre_summary() ORDER BY books_cnt DESC;

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'books'
ORDER BY ordinal_position;
