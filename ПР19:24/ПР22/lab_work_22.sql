-- Практика 22. Створення процедур у PostgreSQL
-- Виконавець: Драницький Павло, група ІТ-31. Варіант 9 (університет), база university_db.
-- Атомарна пара змін: INSERT нової оцінки в grades + UPDATE семестру предмета в subjects.
-- Значення «очікується» в коментарях перевір на своєму сервері та за потреби виправ на фактичні.
-- Увага: pgAdmin зупиняє скрипт на першій помилці. Команди, що завершуються помилкою
-- (позначені «ПОМИЛКА»), виконуй окремо: виділи команду і натисни F5.

-- ============================================================
-- Завдання 1. Процедура для атомарної пари
-- ============================================================

CREATE PROCEDURE register_grade(p_student_id INTEGER, p_subject_id INTEGER, p_grade INTEGER, p_semester INTEGER)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO grades (student_id, subject_id, exam_date, grade)
    VALUES (p_student_id, p_subject_id, CURRENT_DATE, p_grade);

    UPDATE subjects SET semester = p_semester WHERE id = p_subject_id;
END;
$$;

-- Стан до виклику
SELECT id, title, semester FROM subjects WHERE id = 3;                 -- очікується: semester = NULL
SELECT COUNT(*) AS grades_of_student_2 FROM grades WHERE student_id = 2;   -- очікується: 0

CALL register_grade(2, 3, 88, 4);

-- Стан після виклику
SELECT id, title, semester FROM subjects WHERE id = 3;                 -- очікується: semester = 4
SELECT id, student_id, subject_id, exam_date, grade, is_excellent
FROM grades WHERE student_id = 2;                                      -- очікується: 1 рядок, grade = 88, is_excellent = false

-- ============================================================
-- Завдання 3. Перевірка вхідних даних (CREATE OR REPLACE з тими самими параметрами)
-- ============================================================

CREATE OR REPLACE PROCEDURE register_grade(p_student_id INTEGER, p_subject_id INTEGER, p_grade INTEGER, p_semester INTEGER)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_grade IS NULL OR p_grade < 0 OR p_grade > 100 THEN
        RAISE EXCEPTION 'Оцінка має бути від 0 до 100, отримано: %', p_grade;
    END IF;

    IF p_semester IS NULL OR p_semester < 1 OR p_semester > 8 THEN
        RAISE EXCEPTION 'Семестр має бути від 1 до 8, отримано: %', p_semester;
    END IF;

    INSERT INTO grades (student_id, subject_id, exam_date, grade)
    VALUES (p_student_id, p_subject_id, CURRENT_DATE, p_grade);

    UPDATE subjects SET semester = p_semester WHERE id = p_subject_id;
END;
$$;

-- Успішний виклик з коректними даними
SELECT id, title, semester FROM subjects WHERE id = 20;   -- до: semester = NULL
CALL register_grade(2, 20, 79, 7);
SELECT id, title, semester FROM subjects WHERE id = 20;   -- після: semester = 7
SELECT id, student_id, subject_id, grade FROM grades WHERE student_id = 2 AND subject_id = 20;   -- 1 рядок, grade = 79

-- Стан перед викликом з некоректними даними
SELECT id, title, semester FROM subjects WHERE id = 21;                           -- semester = NULL
SELECT COUNT(*) FROM grades WHERE student_id = 2 AND subject_id = 21;             -- 0

-- ПОМИЛКА 3.1: оцінка поза шкалою
CALL register_grade(2, 21, 150, 4);
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  Оцінка має бути від 0 до 100, отримано: 150
-- CONTEXT:  PL/pgSQL function register_grade(integer,integer,integer,integer) line 4 at RAISE

-- ПОМИЛКА 3.2: семестр поза діапазоном
CALL register_grade(2, 21, 80, 9);
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  Семестр має бути від 1 до 8, отримано: 9
-- CONTEXT:  PL/pgSQL function register_grade(integer,integer,integer,integer) line 8 at RAISE

-- Підтвердження, що після помилок жодна таблиця не змінилась
SELECT id, title, semester FROM subjects WHERE id = 21;                           -- очікується: semester = NULL
SELECT COUNT(*) FROM grades WHERE student_id = 2 AND subject_id = 21;             -- очікується: 0

-- ============================================================
-- Завдання 4. OUT-параметр: процедура повертає id доданої оцінки
-- ============================================================

CREATE PROCEDURE register_grade_ret(
    p_student_id INTEGER,
    p_subject_id INTEGER,
    p_grade INTEGER,
    p_semester INTEGER,
    OUT p_grade_id INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_grade IS NULL OR p_grade < 0 OR p_grade > 100 THEN
        RAISE EXCEPTION 'Оцінка має бути від 0 до 100, отримано: %', p_grade;
    END IF;

    IF p_semester IS NULL OR p_semester < 1 OR p_semester > 8 THEN
        RAISE EXCEPTION 'Семестр має бути від 1 до 8, отримано: %', p_semester;
    END IF;

    INSERT INTO grades (student_id, subject_id, exam_date, grade)
    VALUES (p_student_id, p_subject_id, CURRENT_DATE, p_grade)
    RETURNING id INTO p_grade_id;

    UPDATE subjects SET semester = p_semester WHERE id = p_subject_id;
END;
$$;

CALL register_grade_ret(5, 21, 91, 6, NULL);
-- очікується: один рядок з колонкою p_grade_id (id щойно доданої оцінки)

SELECT MAX(id) FROM grades;
-- очікується: те саме число, що повернула процедура

-- Режими параметрів обох процедур (аналог \df у psql)
SELECT proname, prokind, pg_get_function_arguments(oid) AS arguments
FROM pg_proc
WHERE proname IN ('register_grade', 'register_grade_ret')
ORDER BY proname;
-- очікується:
--   register_grade     | p | p_student_id integer, p_subject_id integer, p_grade integer, p_semester integer
--   register_grade_ret | p | p_student_id integer, p_subject_id integer, p_grade integer, p_semester integer, OUT p_grade_id integer
-- (prokind = p означає procedure; у pgAdmin вони у вітці Procedures схеми public)

-- ============================================================
-- Завдання 2. Свідомі помилки виклику (виконувати окремо)
-- ============================================================

-- ПОМИЛКА 2.1: виклик через SELECT замість CALL
SELECT register_grade(2, 3, 88, 4);
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  register_grade(integer, integer, integer, integer) is a procedure
-- LINE 1: SELECT register_grade(2, 3, 88, 4);
--                ^
-- HINT:  To call a procedure, use CALL.

-- ПОМИЛКА 2.2: CALL з меншою кількістю аргументів, ніж оголошено
CALL register_grade(2, 3, 88);
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  procedure register_grade(integer, integer, integer) does not exist
-- LINE 1: CALL register_grade(2, 3, 88);
--              ^
-- HINT:  No procedure matches the given name and argument types. You might need to add explicit type casts.
