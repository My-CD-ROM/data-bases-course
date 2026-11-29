-- Практика 19. Перенесення бази (варіант 9, університет) з SQLite у PostgreSQL
-- Виконавець: Драницький Павло, група ІТ-31
-- База даних: university_db (створена у pgAdmin: Databases -> Create -> Database)
-- Таблиці: university (вимір 1), subjects (вимір 2), grades (факти)

-- ============================================================
-- Завдання 2. Переклад трьох CREATE TABLE (спершу виміри, потім факти)
-- ============================================================

CREATE TABLE university (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    last_name TEXT NOT NULL,
    first_name TEXT,
    group_name TEXT,
    admission_year INTEGER DEFAULT 2026
);

CREATE TABLE subjects (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title TEXT NOT NULL UNIQUE,
    credits INTEGER NOT NULL,
    semester INTEGER,
    -- згенерований стовпець з практики 18 (у SQLite: VIRTUAL, у PostgreSQL: STORED)
    hours INTEGER GENERATED ALWAYS AS (credits * 30) STORED
);

CREATE TABLE grades (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_id INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    exam_date DATE NOT NULL,
    grade INTEGER NOT NULL CHECK (grade >= 0 AND grade <= 100),
    -- згенерований стовпець з практики 18 (у SQLite: INTEGER 0/1, у PostgreSQL: BOOLEAN)
    is_excellent BOOLEAN GENERATED ALWAYS AS (grade >= 90) STORED,
    FOREIGN KEY (student_id) REFERENCES university (id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subjects (id) ON DELETE RESTRICT
);

-- Індекси з практики 18
CREATE INDEX idx_grades_student_subject ON grades (student_id, subject_id);
CREATE INDEX idx_grades_date ON grades (exam_date);

-- ============================================================
-- Завдання 3. Перенесення даних (виконується в pgAdmin, не SQL-командами)
-- Порядок: university -> subjects -> grades
-- CSV з SQLite: university (id, last_name, first_name, group_name, admission_year),
--               subjects (id, title, credits, semester)       -- без hours,
--               grades (id, student_id, subject_id, exam_date, grade) -- без is_excellent.
-- pgAdmin: правий клік на таблиці -> Import/Export Data -> Import, формат csv, Options -> Header.
-- ============================================================

-- ============================================================
-- Завдання 4. Виправлення лічильників id
-- ============================================================

SELECT setval(pg_get_serial_sequence('university', 'id'), (SELECT MAX(id) FROM university));
SELECT setval(pg_get_serial_sequence('subjects', 'id'), (SELECT MAX(id) FROM subjects));
SELECT setval(pg_get_serial_sequence('grades', 'id'), (SELECT MAX(id) FROM grades));

-- Перевірочні INSERT без явного id: лічильник має продовжити нумерацію
INSERT INTO university (last_name, first_name, group_name, admission_year)
VALUES ('Тестовий', 'Студент', 'ІТ-99', 2026)
RETURNING id;   -- очікується 8 (у SQLite було 7 рядків, максимальний id = 7)

INSERT INTO subjects (title, credits, semester)
VALUES ('Тестовий предмет', 3, 1)
RETURNING id, hours;   -- очікується id = 22, hours = 90

INSERT INTO grades (student_id, subject_id, exam_date, grade)
VALUES (1, 1, '2026-06-20', 70)
RETURNING id, is_excellent;   -- очікується id = 13, is_excellent = false

-- ============================================================
-- Завдання 5. Перевірка цілісності перенесення
-- ============================================================
-- COUNT(*) у SQLite (до перенесення): university = 7, subjects = 21, grades = 12.
-- Очікувано в PostgreSQL з урахуванням тестових рядків із завдання 4: 8, 22, 13.

SELECT 'university' AS table_name, COUNT(*) AS rows_in_postgres FROM university
UNION ALL
SELECT 'subjects', COUNT(*) FROM subjects
UNION ALL
SELECT 'grades', COUNT(*) FROM grades;

-- Підтвердження збігу:
--   university: SQLite 7 + 1 тестовий = 8  -> PostgreSQL 8  (збігається)
--   subjects:   SQLite 21 + 1 тестовий = 22 -> PostgreSQL 22 (збігається)
--   grades:     SQLite 12 + 1 тестовий = 13 -> PostgreSQL 13 (збігається)

-- Свідома помилка: рядок з неіснуючим student_id (виконувати останнім у скрипті)
INSERT INTO grades (student_id, subject_id, exam_date, grade)
VALUES (999, 1, '2026-06-20', 70);

-- Текст помилки PostgreSQL (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  insert or update on table "grades" violates foreign key constraint "grades_student_id_fkey"
-- DETAIL:  Key (student_id)=(999) is not present in table "university".
