-- Практика 23. Транзакції та обробка помилок у процедурах PostgreSQL
-- Виконавець: Драницький Павло, група ІТ-31. Варіант 9 (університет), база university_db.
-- Бізнес-операція: виставлення оцінки (set_grade): оцінка 0..100, дисципліна існує;
--   якщо оцінка студента з цієї дисципліни вже є, то UPDATE, інакше INSERT у grades.
-- Порційне оновлення: subjects.credits + N з межею (raise_credits).
--
-- ВАЖЛИВО: виконуй файл частинами, а не весь одразу.
-- 1) Команди CALL, позначені «ВИКОНУВАТИ ОКРЕМО», виділяй і запускай по одній (F5): якщо запустити
--    їх разом з іншими командами, pgAdmin виконає все в одній неявній транзакції
--    (для raise_credits це дає помилку invalid transaction termination).
-- 2) Команди, що завершуються помилкою, теж запускай окремо, бо pgAdmin зупиняє скрипт на першій помилці.
-- Значення «очікується» перевір на своєму сервері й за потреби виправ на фактичні.

-- ============================================================
-- Завдання 1. Процедура бізнес-операції з перевірками
-- ============================================================

CREATE PROCEDURE set_grade(p_student_id INTEGER, p_subject_id INTEGER, p_grade INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_title TEXT;
    v_grade_id INTEGER;
BEGIN
    IF p_grade IS NULL OR p_grade < 0 OR p_grade > 100 THEN
        RAISE EXCEPTION 'Оцінка має бути від 0 до 100, отримано %', p_grade;
    END IF;

    SELECT title INTO v_title FROM subjects WHERE id = p_subject_id FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Дисципліни з id % не існує', p_subject_id;
    END IF;

    -- остання наявна оцінка цього студента з цієї дисципліни
    SELECT id INTO v_grade_id
    FROM grades
    WHERE student_id = p_student_id AND subject_id = p_subject_id
    ORDER BY id DESC
    LIMIT 1
    FOR UPDATE;

    IF FOUND THEN
        UPDATE grades SET grade = p_grade, exam_date = CURRENT_DATE WHERE id = v_grade_id;
        RAISE NOTICE 'Оцінку студента % з дисципліни «%» оновлено: %', p_student_id, v_title, p_grade;
    ELSE
        INSERT INTO grades (student_id, subject_id, exam_date, grade)
        VALUES (p_student_id, p_subject_id, CURRENT_DATE, p_grade);
        RAISE NOTICE 'Оцінку студента % з дисципліни «%» додано: %', p_student_id, v_title, p_grade;
    END IF;
END;
$$;

-- Стан до викликів
SELECT id, student_id, subject_id, exam_date, grade FROM grades WHERE student_id = 4 ORDER BY id;
-- очікується: 1 рядок (дисципліна 3, оцінка 89)
SELECT COUNT(*) AS cnt, SUM(grade) AS total FROM grades;   -- запиши значення для порівняння

-- Успішний виклик 1: оцінки з дисципліни 1 у студента 4 ще немає, тож INSERT
CALL set_grade(4, 1, 85);   -- ВИКОНУВАТИ ОКРЕМО
-- очікується: NOTICE:  Оцінку студента 4 з дисципліни «Вища математика» додано: 85

-- Успішний виклик 2: оцінка з дисципліни 3 уже є, тож UPDATE
CALL set_grade(4, 3, 93);   -- ВИКОНУВАТИ ОКРЕМО
-- очікується: NOTICE:  Оцінку студента 4 з дисципліни «Бази даних» оновлено: 93

SELECT id, student_id, subject_id, exam_date, grade, is_excellent FROM grades WHERE student_id = 4 ORDER BY id;
-- очікується: 2 рядки: (дисципліна 3, оцінка 93, is_excellent = true) і новий (дисципліна 1, оцінка 85)

-- Знімок для порівняння після невдалих викликів
SELECT COUNT(*) AS cnt, SUM(grade) AS total FROM grades;   -- запиши значення

-- ПОМИЛКА 1.1: оцінка поза шкалою (ВИКОНУВАТИ ОКРЕМО)
CALL set_grade(4, 1, 150);
-- очікується: ERROR:  Оцінка має бути від 0 до 100, отримано 150

-- ПОМИЛКА 1.2: неіснуюча дисципліна (ВИКОНУВАТИ ОКРЕМО)
CALL set_grade(4, 99, 80);
-- очікується: ERROR:  Дисципліни з id 99 не існує

-- Підтвердження, що після невдалих викликів нічого не змінилось
SELECT COUNT(*) AS cnt, SUM(grade) AS total FROM grades;   -- очікується: ті самі значення, що у знімку вище
SELECT id, student_id, subject_id, grade FROM grades WHERE student_id = 4 ORDER BY id;   -- ті самі 2 рядки

-- ============================================================
-- Завдання 2. Зрозуміле повідомлення замість системної помилки
-- ============================================================

-- Системна помилка: студента 99 не існує, процедура студента не перевіряє (ВИКОНУВАТИ ОКРЕМО)
CALL set_grade(99, 2, 80);
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  insert or update on table "grades" violates foreign key constraint "grades_student_id_fkey"
-- DETAIL:  Key (student_id)=(99) is not present in table "university".

-- Та сама процедура, INSERT загорнуто в блок EXCEPTION
CREATE OR REPLACE PROCEDURE set_grade(p_student_id INTEGER, p_subject_id INTEGER, p_grade INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_title TEXT;
    v_grade_id INTEGER;
BEGIN
    IF p_grade IS NULL OR p_grade < 0 OR p_grade > 100 THEN
        RAISE EXCEPTION 'Оцінка має бути від 0 до 100, отримано %', p_grade;
    END IF;

    SELECT title INTO v_title FROM subjects WHERE id = p_subject_id FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Дисципліни з id % не існує', p_subject_id;
    END IF;

    SELECT id INTO v_grade_id
    FROM grades
    WHERE student_id = p_student_id AND subject_id = p_subject_id
    ORDER BY id DESC
    LIMIT 1
    FOR UPDATE;

    IF FOUND THEN
        UPDATE grades SET grade = p_grade, exam_date = CURRENT_DATE WHERE id = v_grade_id;
        RAISE NOTICE 'Оцінку студента % з дисципліни «%» оновлено: %', p_student_id, v_title, p_grade;
    ELSE
        BEGIN
            INSERT INTO grades (student_id, subject_id, exam_date, grade)
            VALUES (p_student_id, p_subject_id, CURRENT_DATE, p_grade);
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE EXCEPTION 'Студента з id % не існує', p_student_id;
        END;
        RAISE NOTICE 'Оцінку студента % з дисципліни «%» додано: %', p_student_id, v_title, p_grade;
    END IF;
END;
$$;

-- Повторний виклик (ВИКОНУВАТИ ОКРЕМО)
CALL set_grade(99, 2, 80);
-- Нове повідомлення (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  Студента з id 99 не існує

-- Нічого не змінилось
SELECT COUNT(*) AS cnt, SUM(grade) AS total FROM grades;   -- очікується: ті самі значення, що й раніше

-- ============================================================
-- Завдання 3. Порційна обробка з COMMIT
-- ============================================================

CREATE PROCEDURE raise_credits(p_delta INTEGER, p_max INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_new INTEGER;
BEGIN
    FOR r IN SELECT id, credits FROM subjects ORDER BY id LOOP
        v_new := r.credits + p_delta;
        IF v_new > p_max THEN
            RAISE EXCEPTION 'Кредити дисципліни % перевищили б межу: %', r.id, v_new;
        END IF;
        UPDATE subjects SET credits = v_new WHERE id = r.id;
        COMMIT;
    END LOOP;
END;
$$;

-- Значення до виклику
SELECT id, title, credits FROM subjects ORDER BY id;
-- очікується (id: credits): 1:5, 2:6, 3:4, 4:5, 5:4, 6:3, 7:4, 8:5, 9:4, 10:5, 11:4, 12:5, 13:3, 14:3,
--   15:4, 16:4, 17:5, 18:5, 19:3, 20:4, 21:5, 22:3 (тестовий предмет з практики 19)

-- Дисципліна 1 має 5 кредитів, дисципліна 2 має 6; межа 6 при зміні +1 перериває цикл на дисципліні 2
CALL raise_credits(1, 6);   -- ВИКОНУВАТИ ОКРЕМО
-- очікується: ERROR:  Кредити дисципліни 2 перевищили б межу: 7

SELECT id, title, credits FROM subjects ORDER BY id;
-- очікується: дисципліна 1 має 6 кредитів (зафіксовано COMMIT), усі інші без змін

-- ============================================================
-- Завдання 4. Дві пастки керування транзакціями
-- ============================================================

-- (а) CALL усередині явної транзакції (ВИКОНУВАТИ ПО ОДНІЙ КОМАНДІ)
BEGIN;
CALL raise_credits(1, 100);
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  invalid transaction termination
-- CONTEXT:  PL/pgSQL function raise_credits(integer,integer) line 12 at COMMIT
ROLLBACK;

SELECT id, credits FROM subjects WHERE id IN (1, 2);   -- очікується: 6 і 6 (значення не змінились)

-- (б) COMMIT усередині блоку з EXCEPTION: тимчасова версія set_grade
CREATE OR REPLACE PROCEDURE set_grade(p_student_id INTEGER, p_subject_id INTEGER, p_grade INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_title TEXT;
    v_grade_id INTEGER;
BEGIN
    IF p_grade IS NULL OR p_grade < 0 OR p_grade > 100 THEN
        RAISE EXCEPTION 'Оцінка має бути від 0 до 100, отримано %', p_grade;
    END IF;

    SELECT title INTO v_title FROM subjects WHERE id = p_subject_id FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Дисципліни з id % не існує', p_subject_id;
    END IF;

    SELECT id INTO v_grade_id
    FROM grades
    WHERE student_id = p_student_id AND subject_id = p_subject_id
    ORDER BY id DESC
    LIMIT 1
    FOR UPDATE;

    IF FOUND THEN
        UPDATE grades SET grade = p_grade, exam_date = CURRENT_DATE WHERE id = v_grade_id;
        RAISE NOTICE 'Оцінку студента % з дисципліни «%» оновлено: %', p_student_id, v_title, p_grade;
    ELSE
        BEGIN
            INSERT INTO grades (student_id, subject_id, exam_date, grade)
            VALUES (p_student_id, p_subject_id, CURRENT_DATE, p_grade);
            COMMIT;   -- тимчасово, для демонстрації помилки
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE EXCEPTION 'Студента з id % не існує', p_student_id;
        END;
        RAISE NOTICE 'Оцінку студента % з дисципліни «%» додано: %', p_student_id, v_title, p_grade;
    END IF;
END;
$$;

-- Виклик з коректними даними: студент 2, дисципліна 4, оцінки ще немає (ВИКОНУВАТИ ОКРЕМО)
CALL set_grade(2, 4, 70);
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  cannot commit while a subtransaction is active
-- CONTEXT:  PL/pgSQL function set_grade(integer,integer,integer) line ... at COMMIT

SELECT COUNT(*) FROM grades WHERE student_id = 2 AND subject_id = 4;   -- очікується: 0 (оцінку не додано)

-- Повернення робочої версії set_grade (версія із Завдання 2, без COMMIT у блоці)
CREATE OR REPLACE PROCEDURE set_grade(p_student_id INTEGER, p_subject_id INTEGER, p_grade INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_title TEXT;
    v_grade_id INTEGER;
BEGIN
    IF p_grade IS NULL OR p_grade < 0 OR p_grade > 100 THEN
        RAISE EXCEPTION 'Оцінка має бути від 0 до 100, отримано %', p_grade;
    END IF;

    SELECT title INTO v_title FROM subjects WHERE id = p_subject_id FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Дисципліни з id % не існує', p_subject_id;
    END IF;

    SELECT id INTO v_grade_id
    FROM grades
    WHERE student_id = p_student_id AND subject_id = p_subject_id
    ORDER BY id DESC
    LIMIT 1
    FOR UPDATE;

    IF FOUND THEN
        UPDATE grades SET grade = p_grade, exam_date = CURRENT_DATE WHERE id = v_grade_id;
        RAISE NOTICE 'Оцінку студента % з дисципліни «%» оновлено: %', p_student_id, v_title, p_grade;
    ELSE
        BEGIN
            INSERT INTO grades (student_id, subject_id, exam_date, grade)
            VALUES (p_student_id, p_subject_id, CURRENT_DATE, p_grade);
        EXCEPTION
            WHEN foreign_key_violation THEN
                RAISE EXCEPTION 'Студента з id % не існує', p_student_id;
        END;
        RAISE NOTICE 'Оцінку студента % з дисципліни «%» додано: %', p_student_id, v_title, p_grade;
    END IF;
END;
$$;

-- Перевірка, що робоча версія знову працює (ВИКОНУВАТИ ОКРЕМО)
CALL set_grade(2, 4, 70);
-- очікується: NOTICE:  Оцінку студента 2 з дисципліни «Алгоритми та структури даних» додано: 70

-- ============================================================
-- Завдання 5 (додаткове). Із COMMIT і без нього
-- ============================================================

-- Повернення значення, записаного до Завдання 3 (дисципліна 1 мала 5 кредитів)
UPDATE subjects SET credits = 5 WHERE id = 1;
SELECT id, credits FROM subjects WHERE id IN (1, 2);   -- очікується: 5 і 6

-- Та сама процедура без COMMIT у циклі
CREATE OR REPLACE PROCEDURE raise_credits(p_delta INTEGER, p_max INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_new INTEGER;
BEGIN
    FOR r IN SELECT id, credits FROM subjects ORDER BY id LOOP
        v_new := r.credits + p_delta;
        IF v_new > p_max THEN
            RAISE EXCEPTION 'Кредити дисципліни % перевищили б межу: %', r.id, v_new;
        END IF;
        UPDATE subjects SET credits = v_new WHERE id = r.id;
    END LOOP;
END;
$$;

CALL raise_credits(1, 6);   -- ВИКОНУВАТИ ОКРЕМО
-- очікується: ERROR:  Кредити дисципліни 2 перевищили б межу: 7

SELECT id, credits FROM subjects ORDER BY id;
-- очікується: усі значення такі самі, як до виклику (зокрема дисципліна 1 має 5 кредитів): скасовано весь виклик
