--Task1
ALTER TABLE books
ADD COLUMN copies_for_two_branches INTEGER
GENERATED ALWAYS AS (copies_count * 2) VIRTUAL;

SELECT id, title, copies_count, copies_for_two_branches
FROM books
LIMIT 10;

--Task2
ALTER TABLE reservations
ADD COLUMN is_completed INTEGER
GENERATED ALWAYS AS (status = 'completed') VIRTUAL;

SELECT id, status, is_completed
FROM reservations;

--Task3
UPDATE books
SET copies_for_two_branches = 20
WHERE id = 2;

--Task4
SELECT id, title, copies_count, copies_for_two_branches
FROM books
WHERE id = 2;

UPDATE books
SET copies_count = 10
WHERE id = 2;

SELECT id, title, copies_count, copies_for_two_branches
FROM books
WHERE id = 2;

UPDATE books
SET copies_count = 5
WHERE id = 2;

--Task5
SELECT id, title, copies_count, copies_for_two_branches
FROM books
WHERE copies_for_two_branches >= 10
ORDER BY copies_for_two_branches DESC;

