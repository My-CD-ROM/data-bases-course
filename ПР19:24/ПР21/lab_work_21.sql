-- Практика 21. Написання функцій у PostgreSQL (PL/pgSQL)
-- Виконавець: Драницький Павло, група ІТ-31. Варіант 9 (університет), база university_db.
-- Значення «очікується» в коментарях перевір на своєму сервері та за потреби виправ на фактичні.
-- Увага: pgAdmin зупиняє скрипт на першій помилці. Команди, що завершуються помилкою,
-- стоять у кінці файлу; виконуй їх окремо (виділи команду і натисни F5).

-- ============================================================
-- Завдання 1. Скалярна функція з обчисленням: кредити -> години
-- (як згенерований стовпець hours з практики 18, але у вигляді функції)
-- ============================================================

CREATE OR REPLACE FUNCTION credits_to_hours(p_credits INTEGER)
RETURNS INTEGER AS $$
BEGIN
    RETURN p_credits * 30;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

SELECT id, title, credits, credits_to_hours(credits) AS hours_calc, hours AS hours_column
FROM subjects
ORDER BY id;
-- очікується: hours_calc збігається з hours у всіх рядках (наприклад, 5 кредитів -> 150 годин)

-- ============================================================
-- Завдання 2. Скалярна функція з умовною логікою: категорія оцінки
-- ============================================================

CREATE OR REPLACE FUNCTION grade_category(p_grade INTEGER)
RETURNS TEXT AS $$
BEGIN
    IF p_grade IS NULL THEN
        RETURN 'немає оцінки';
    ELSIF p_grade >= 90 THEN
        RETURN 'відмінно';
    ELSIF p_grade >= 75 THEN
        RETURN 'добре';
    ELSIF p_grade >= 60 THEN
        RETURN 'задовільно';
    ELSE
        RETURN 'незадовільно';
    END IF;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

SELECT id, student_id, grade, grade_category(grade) AS category
FROM grades
ORDER BY grade DESC;

-- Перевірка меж і NULL
SELECT t.g AS grade, grade_category(t.g) AS category
FROM (VALUES (100), (90), (89), (75), (74), (60), (59), (0), (NULL::INTEGER)) AS t(g);
-- очікується:
--   100 -> відмінно        90 -> відмінно (межа)   89 -> добре
--   75  -> добре (межа)    74 -> задовільно        60 -> задовільно (межа)
--   59  -> незадовільно    0  -> незадовільно      NULL -> немає оцінки

-- ============================================================
-- Завдання 3. Функція, що повертає таблицю: оцінки одного студента
-- ============================================================

CREATE OR REPLACE FUNCTION grades_by_student(p_student_id INTEGER)
RETURNS TABLE(grade_id INTEGER, subject_title TEXT, exam_date DATE, grade_value INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT g.id, s.title, g.exam_date, g.grade
    FROM grades g
    JOIN subjects s ON s.id = g.subject_id
    WHERE g.student_id = p_student_id
    ORDER BY g.id;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT * FROM grades_by_student(1);
-- очікується 4 рядки (три з практики 18 і тестовий рядок з практики 19)

-- Прямий SELECT з тим самим значенням
SELECT g.id, s.title, g.exam_date, g.grade
FROM grades g
JOIN subjects s ON s.id = g.subject_id
WHERE g.student_id = 1
ORDER BY g.id;

-- Підтвердження збігу: різниця в обидва боки має бути порожньою (0 рядків)
(SELECT * FROM grades_by_student(1)
 EXCEPT
 SELECT g.id, s.title, g.exam_date, g.grade
 FROM grades g JOIN subjects s ON s.id = g.subject_id WHERE g.student_id = 1)
UNION ALL
(SELECT g.id, s.title, g.exam_date, g.grade
 FROM grades g JOIN subjects s ON s.id = g.subject_id WHERE g.student_id = 1
 EXCEPT
 SELECT * FROM grades_by_student(1));
-- очікується: 0 рядків

-- ============================================================
-- Завдання 5. Функція в WHERE
-- ============================================================

-- З функцією
SELECT g.id, g.student_id, g.grade
FROM grades g
WHERE grade_category(g.grade) = 'відмінно'
ORDER BY g.id;

-- Те саме з розгорнутою логікою через CASE
SELECT g.id, g.student_id, g.grade
FROM grades g
WHERE CASE
          WHEN g.grade IS NULL THEN 'немає оцінки'
          WHEN g.grade >= 90 THEN 'відмінно'
          WHEN g.grade >= 75 THEN 'добре'
          WHEN g.grade >= 60 THEN 'задовільно'
          ELSE 'незадовільно'
      END = 'відмінно'
ORDER BY g.id;
-- очікується: обидва запити повертають однакові рядки (оцінки 90, 92, 95, 91)

-- ============================================================
-- Завдання 6 (підготовка). Перевірка типів колонок, які повертаємо
-- ============================================================

SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name IN ('university', 'subjects', 'grades')
ORDER BY table_name, ordinal_position;
-- очікується: текстові колонки мають тип text, числові integer, exam_date має тип date

-- Виправлення способом 1: приведення типу в запиті COUNT(*)::INTEGER
CREATE OR REPLACE FUNCTION group_counts_cast()
RETURNS TABLE(group_name TEXT, students_count INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT u.group_name, COUNT(*)::INTEGER
    FROM university u
    GROUP BY u.group_name
    ORDER BY u.group_name;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT * FROM group_counts_cast();

-- Виправлення способом 2: тип BIGINT в оголошенні
CREATE OR REPLACE FUNCTION group_counts_bigint()
RETURNS TABLE(group_name TEXT, students_count BIGINT) AS $$
BEGIN
    RETURN QUERY
    SELECT u.group_name, COUNT(*)
    FROM university u
    GROUP BY u.group_name
    ORDER BY u.group_name;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT * FROM group_counts_bigint();
-- очікується: обидві функції повертають однакові групи й кількості

-- ============================================================
-- ДАЛІ КОМАНДИ, ЯКІ ЗАВЕРШУЮТЬСЯ ПОМИЛКОЮ (виконувати по одній)
-- ============================================================

-- Завдання 4. COMMIT усередині функції (створення проходить, помилка виникає під час виклику)
CREATE OR REPLACE FUNCTION function_with_commit()
RETURNS VOID AS $$
BEGIN
    PERFORM 1;
    COMMIT;
END;
$$ LANGUAGE plpgsql;

SELECT function_with_commit();
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  invalid transaction termination
-- CONTEXT:  PL/pgSQL function function_with_commit() line 4 at COMMIT

-- Завдання 6. Невідповідність типів: COUNT(*) повертає BIGINT, а колонку оголошено як INTEGER
CREATE OR REPLACE FUNCTION group_counts_bad()
RETURNS TABLE(group_name TEXT, students_count INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT u.group_name, COUNT(*)
    FROM university u
    GROUP BY u.group_name;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT * FROM group_counts_bad();
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  structure of query does not match function result type
-- DETAIL:  Returned type bigint at ordinal position 2, but query expects integer.
-- CONTEXT:  PL/pgSQL function group_counts_bad() line 3 at RETURN QUERY

-- Завдання 6 (додатково). Той самий механізм для текстових типів: group_name має тип text,
-- а оголошено VARCHAR
CREATE OR REPLACE FUNCTION group_counts_varchar()
RETURNS TABLE(group_name VARCHAR, students_count INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT u.group_name, COUNT(*)::INTEGER
    FROM university u
    GROUP BY u.group_name;
END;
$$ LANGUAGE plpgsql STABLE;

SELECT * FROM group_counts_varchar();
-- Текст помилки (вставити точний текст зі свого pgAdmin; очікується такий):
-- ERROR:  structure of query does not match function result type
-- DETAIL:  Returned type text at ordinal position 1, but query expects character varying.
