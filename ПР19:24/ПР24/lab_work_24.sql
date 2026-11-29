-- Практика 24. Реалізація тригерів
-- Виконавець: Драницький Павло, група ІТ-31. Варіант 9 (університет), база university_db.
-- Основна таблиця: grades. Журнал: grades_log.
-- AFTER-тригер trg_grades_log пише зміни оцінки в журнал.
-- BEFORE-тригер trg_grades_check_date забороняє дату екзамену в майбутньому.
--
-- Значення «очікується» в коментарях перевір на своєму сервері та за потреби виправ на фактичні.
-- Команди, що завершуються помилкою (позначені «ПОМИЛКА»), виконуй окремо:
-- виділи команду і натисни F5, бо pgAdmin зупиняє скрипт на першій помилці.

-- ============================================================
-- Завдання 1. Таблиця журналу
-- ============================================================

CREATE TABLE grades_log (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    grade_id INTEGER,
    action TEXT,
    old_grade INTEGER,
    new_grade INTEGER,
    logged_at TIMESTAMP DEFAULT now()
);

-- ============================================================
-- Завдання 2. AFTER-тригер для журналу змін
-- ============================================================

CREATE OR REPLACE FUNCTION log_grade_change() RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO grades_log (grade_id, action, old_grade, new_grade)
        VALUES (NEW.id, 'INSERT', NULL, NEW.grade);
    ELSIF TG_OP = 'UPDATE' THEN
        -- у журнал потрапляють лише зміни самої оцінки
        IF OLD.grade IS DISTINCT FROM NEW.grade THEN
            INSERT INTO grades_log (grade_id, action, old_grade, new_grade)
            VALUES (NEW.id, 'UPDATE', OLD.grade, NEW.grade);
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_grades_log
AFTER INSERT OR UPDATE ON grades
FOR EACH ROW
EXECUTE FUNCTION log_grade_change();

-- Перевірка: INSERT і UPDATE над grades без жодного явного звернення до журналу
SELECT COUNT(*) FROM grades_log;   -- очікується: 0

INSERT INTO grades (student_id, subject_id, exam_date, grade)
VALUES (7, 1, '2026-06-20', 82);

UPDATE grades SET grade = 88
WHERE student_id = 7 AND subject_id = 1 AND exam_date = '2026-06-20';

SELECT id, grade_id, action, old_grade, new_grade, logged_at FROM grades_log ORDER BY id;
-- очікується 2 рядки (записи з'явилися автоматично):
--   (…, INSERT, NULL, 82)
--   (…, UPDATE, 82, 88)

-- ============================================================
-- Завдання 3. BEFORE-тригер для перевірки: дата екзамену не може бути в майбутньому
-- ============================================================

CREATE OR REPLACE FUNCTION check_grade_date() RETURNS TRIGGER AS $$
BEGIN
    IF NEW.exam_date > CURRENT_DATE THEN
        RAISE EXCEPTION 'Дата екзамену % не може бути в майбутньому', NEW.exam_date;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_grades_check_date
BEFORE INSERT OR UPDATE ON grades
FOR EACH ROW
EXECUTE FUNCTION check_grade_date();

-- ============================================================
-- Завдання 4. Перевірка блокування (ВИКОНУВАТИ ОКРЕМО)
-- ============================================================

-- ПОМИЛКА 4.1: INSERT з датою в майбутньому
INSERT INTO grades (student_id, subject_id, exam_date, grade)
VALUES (7, 3, '2030-01-01', 90);
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  Дата екзамену 2030-01-01 не може бути в майбутньому
-- CONTEXT:  PL/pgSQL function check_grade_date() line 4 at RAISE

-- Рядок не потрапив у таблицю, а в журналі немає запису
SELECT COUNT(*) FROM grades WHERE exam_date > CURRENT_DATE;   -- очікується: 0
SELECT COUNT(*) FROM grades_log;                              -- очікується: 2 (як було)

-- ПОМИЛКА 4.2 (додатково): UPDATE, що порушує ту саму умову
UPDATE grades SET exam_date = '2030-01-01'
WHERE student_id = 7 AND subject_id = 1 AND exam_date = '2026-06-20';
-- очікується та сама помилка: ERROR:  Дата екзамену 2030-01-01 не може бути в майбутньому

SELECT id, student_id, subject_id, exam_date, grade
FROM grades
WHERE student_id = 7 AND subject_id = 1;
-- очікується: рядок без змін (exam_date = 2026-06-20, grade = 88)

-- ============================================================
-- Завдання 5. Підсумкова перевірка обох тригерів разом
-- ============================================================

SELECT COUNT(*) AS log_before FROM grades_log;   -- очікується: 2

-- Успішна зміна: дата коректна, тригер перевірки пропускає, тригер журналу записує
UPDATE grades SET grade = 95
WHERE student_id = 7 AND subject_id = 1 AND exam_date = '2026-06-20';

SELECT COUNT(*) AS log_after_success FROM grades_log;   -- очікується: 3 (+1 запис)

-- Неуспішна спроба (ВИКОНУВАТИ ОКРЕМО): заблокована BEFORE-тригером
UPDATE grades SET grade = 60, exam_date = '2030-01-01'
WHERE student_id = 7 AND subject_id = 1 AND exam_date = '2026-06-20';
-- очікується: ERROR:  Дата екзамену 2030-01-01 не може бути в майбутньому

-- Підсумковий звіт
SELECT COUNT(*) AS log_after_failure FROM grades_log;   -- очікується: 3 (спроба в журнал не потрапила)

SELECT id, grade_id, action, old_grade, new_grade
FROM grades_log
WHERE grade_id = (SELECT id FROM grades WHERE student_id = 7 AND subject_id = 1 AND exam_date = '2026-06-20')
ORDER BY id;
-- очікується 3 рядки: INSERT (NULL -> 82), UPDATE (82 -> 88), UPDATE (88 -> 95); запису 95 -> 60 немає

SELECT id, student_id, subject_id, exam_date, grade, is_excellent
FROM grades
WHERE student_id = 7 AND subject_id = 1;
-- очікується: grade = 95, is_excellent = true, exam_date = 2026-06-20 (невдала спроба нічого не змінила)
