-- Практична 18. Згенеровані стовпці у SQLite

-- Завдання 1. Похідне числове значення
ALTER TABLE books
ADD COLUMN copies_with_reserve INTEGER
GENERATED ALWAYS AS (copies_count + 1) VIRTUAL;

SELECT id, title, copies_count, copies_with_reserve
FROM books
ORDER BY id;

-- Завдання 2. Похідний логічний прапорець
ALTER TABLE books
ADD COLUMN is_novel INTEGER
GENERATED ALWAYS AS (genre = 'роман') VIRTUAL;

SELECT id, title, genre, is_novel
FROM books
ORDER BY id;

-- Завдання 3. Спроба змінити згенерований стовпець
-- Команду нижче було виконано окремо.
-- UPDATE books
-- SET copies_with_reserve = 100
-- WHERE id = 1;
-- Очікувана помилка SQLite:
-- cannot UPDATE generated column "copies_with_reserve"

-- Завдання 4. Зміна базового стовпця
UPDATE books
SET copies_count = copies_count + 1
WHERE id = 1;

SELECT id, title, copies_count, copies_with_reserve
FROM books
WHERE id = 1;

-- Завдання 5. Фільтрація за згенерованим стовпцем
SELECT id, title, copies_count, copies_with_reserve
FROM books
WHERE copies_with_reserve > 3
ORDER BY copies_with_reserve DESC;
