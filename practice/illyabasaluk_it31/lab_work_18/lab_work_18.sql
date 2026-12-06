-- Практична робота №18
-- Варіант 1: Бібліотека
-- Згенеровані стовпці у SQLite

-- ==========================================
-- Завдання 1. Похідне числове значення
-- ==========================================

ALTER TABLE books
ADD COLUMN copies_total_value REAL
GENERATED ALWAYS AS (copies_count * 200) VIRTUAL;

SELECT id, title, copies_count, copies_total_value
FROM books;

-- Приклад: Кобзар — 5 примірників, 1000 грн.

-- ==========================================
-- Завдання 2. Похідний логічний прапорець
-- ==========================================

ALTER TABLE books
ADD COLUMN is_classic INTEGER
GENERATED ALWAYS AS (publication_year < 1950) VIRTUAL;

SELECT id, title, publication_year, is_classic
FROM books;

-- 1 — видання до 1950 року.
-- 0 — видання 1950 року або пізніше.
-- NULL — рік видання не вказаний.

-- ==========================================
-- Завдання 3. Спроба прямої зміни
-- ==========================================

-- Виконано окремо, оскільки команда завершується помилкою:
-- UPDATE books
-- SET copies_total_value = 100
-- WHERE id = 1;

-- Точна помилка SQLite:
-- cannot UPDATE generated column "copies_total_value"

-- ==========================================
-- Завдання 4. Автоматичний перерахунок
-- ==========================================

-- Початковий результат для книги Кобзар:
-- copies_count = 5
-- copies_total_value = 1000.0

UPDATE books
SET copies_count = 7
WHERE id = 1;

SELECT id, title, copies_count, copies_total_value
FROM books
WHERE id = 1;

-- Результат після UPDATE:
-- copies_count = 7
-- copies_total_value = 1400.0

-- ==========================================
-- Завдання 5. WHERE за згенерованим стовпцем
-- ==========================================

SELECT title, copies_count, copies_total_value
FROM books
WHERE copies_total_value > 800;

-- Результат:
-- Кобзар                 | 7 | 1400.0
-- Захар Беркут           | 6 | 1200.0
-- Чорна рада             | 6 | 1200.0

-- Кінець практичної роботи №18
