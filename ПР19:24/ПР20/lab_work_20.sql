-- Практика 20. Створення та застосування Views у PostgreSQL
-- Виконавець: Драницький Павло, група ІТ-31. Варіант 9 (університет), база university_db.
-- Початковий стан після практики 19: university = 8 рядків (разом з тестовим), subjects = 22, grades = 13.
-- Значення в коментарях «очікується» перевір на своєму сервері; якщо у тебе інша кількість рядків, впиши фактичну.
-- Увага: pgAdmin зупиняє скрипт на першій помилці. Дві команди з помилками стоять у самому кінці,
-- виконуй їх окремо (виділи команду і натисни F5).

-- ============================================================
-- Завдання 1. Подання-фільтр: студенти, прийняті у 2023 році або пізніше
-- (стовпець group_name навмисно не включено: він потрібен для Завдання 3)
-- ============================================================

CREATE VIEW students_recent AS
SELECT id, last_name, first_name, admission_year
FROM university
WHERE admission_year >= 2023;

SELECT * FROM students_recent;
-- очікується 3 рядки: Іванов (2023), Коваленко (2026), Тестовий (2026)

-- ============================================================
-- Завдання 2. Подання завжди актуальне
-- ============================================================

SELECT COUNT(*) FROM students_recent;   -- до INSERT: очікується 3

INSERT INTO university (last_name, first_name, group_name, admission_year)
VALUES ('Мазур', 'Тарас', 'ІТ-24', 2024);

SELECT COUNT(*) FROM students_recent;   -- після INSERT: очікується 4 (без жодної додаткової команди)

-- ============================================================
-- Завдання 3. INSERT через просте подання (одна таблиця, без JOIN і агрегатів)
-- ============================================================

INSERT INTO students_recent (last_name, first_name, admission_year)
VALUES ('Шевчук', 'Олена', 2025);

-- Що потрапило в базову таблицю:
SELECT id, last_name, first_name, group_name, admission_year
FROM university
WHERE last_name = 'Шевчук';
-- очікується: id згенеровано автоматично, group_name = NULL (немає в поданні й немає DEFAULT),
-- admission_year = 2025 (значення, яке ми передали)

-- ============================================================
-- Завдання 4. Матеріалізоване подання і REFRESH
-- ============================================================

CREATE MATERIALIZED VIEW students_recent_mat AS
SELECT id, last_name, first_name, admission_year
FROM university
WHERE admission_year >= 2023;

SELECT COUNT(*) FROM students_recent;       -- очікується 5
SELECT COUNT(*) FROM students_recent_mat;   -- очікується 5 (знімок зроблено щойно)

INSERT INTO university (last_name, first_name, group_name, admission_year)
VALUES ('Литвин', 'Назар', 'ІТ-25', 2025);

SELECT COUNT(*) FROM students_recent;       -- до REFRESH: очікується 6 (звичайне подання бачить одразу)
SELECT COUNT(*) FROM students_recent_mat;   -- до REFRESH: очікується 5 (знімок застарів)

REFRESH MATERIALIZED VIEW students_recent_mat;

SELECT COUNT(*) FROM students_recent_mat;   -- після REFRESH: очікується 6 (дані «підхопилися» саме тут)

-- ============================================================
-- Завдання 5. CREATE OR REPLACE VIEW: нова колонка group_name додана в кінець списку
-- ============================================================

CREATE OR REPLACE VIEW students_recent AS
SELECT id, last_name, first_name, admission_year, group_name
FROM university
WHERE admission_year >= 2023;

SELECT * FROM students_recent;   -- тепер є колонка group_name, DROP VIEW не використовувався

-- ============================================================
-- Завдання 6. Які подання можна змінювати
-- ============================================================

-- Подання з JOIN (оцінки зі прізвищами студентів)
CREATE VIEW grades_with_students AS
SELECT g.id, u.last_name, g.subject_id, g.grade
FROM grades g
JOIN university u ON u.id = g.student_id;

-- WITH CHECK OPTION для подання із Завдання 1 (список колонок залишається тим самим, що й у Завданні 5)
CREATE OR REPLACE VIEW students_recent AS
SELECT id, last_name, first_name, admission_year, group_name
FROM university
WHERE admission_year >= 2023
WITH CHECK OPTION;

-- Рядок, що відповідає умові WHERE (admission_year >= 2023): проходить
INSERT INTO students_recent (last_name, first_name, admission_year, group_name)
VALUES ('Гнатюк', 'Дмитро', 2024, 'ІТ-24');

-- ---- Далі команди, які завершуються помилкою (виконувати по одній) ----

-- 6.1. INSERT через подання з JOIN
INSERT INTO grades_with_students (last_name, subject_id, grade)
VALUES ('Петренко', 1, 80);
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  cannot insert into view "grades_with_students"
-- DETAIL:  Views that do not select from a single table or view are not automatically updatable.
-- HINT:  To enable inserting into the view, provide an INSTEAD OF INSERT trigger or an unconditional ON INSERT DO INSTEAD rule.

-- 6.2. Рядок, що НЕ відповідає умові WHERE (admission_year = 2020 < 2023): відхиляється
INSERT INTO students_recent (last_name, first_name, admission_year, group_name)
VALUES ('Старий', 'Студент', 2020, 'ІТ-20');
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  new row violates check option for view "students_recent"
-- DETAIL:  Failing row contains (..., Старий, Студент, ІТ-20, 2020).
