# Практична робота №20
**Виконала:** студентка групи IT-31 Наумчук Владислава

**Task1. Створення представлення активних позик**

```sql
--Task1
CREATE VIEW active_loans AS
SELECT id, book_id, reader_id, loan_date, return_date
FROM loans
WHERE return_date IS NULL;
```

Я створила представлення `active_loans`, яке відображає активні позики, тобто записи, у яких дата повернення відсутня.

**Task2. Додавання запису через представлення**

```sql
--Task2
INSERT INTO loans (book_id, reader_id, loan_date, return_date)
VALUES (1, 1, CURRENT_DATE, NULL);
```

Я додала новий запис до таблиці `loans` та перевірила його відображення у представленні `active_loans`.

**Task3. Зміна структури представлення**

```sql
--Task3
DROP VIEW active_loans;

CREATE VIEW active_loans AS
SELECT id, book_id, reader_id, loan_date
FROM loans
WHERE return_date IS NULL;

INSERT INTO active_loans (book_id, reader_id, loan_date)
VALUES (2, 2, CURRENT_DATE);
```

Я змінила структуру представлення, прибравши стовпець `return_date`, та перевірила можливість додавання запису через нього.

**Task4. Створення матеріалізованого представлення**

```sql
--Task4
CREATE MATERIALIZED VIEW active_loans_materialized AS
SELECT id, book_id, reader_id, loan_date, return_date
FROM loans
WHERE return_date IS NULL;

REFRESH MATERIALIZED VIEW active_loans_materialized;
```

Я створила матеріалізоване представлення та перевірила, що його дані не оновлюються автоматично після додавання нових записів. Для оновлення використала `REFRESH MATERIALIZED VIEW`.

**Task5. Заміна представлення**

```sql
--Task5
CREATE OR REPLACE VIEW active_loans AS
SELECT id, book_id, reader_id, loan_date, return_date
FROM loans
WHERE return_date IS NULL;
```

Я використала `CREATE OR REPLACE VIEW` для зміни структури вже створеного представлення.

**Task6. Представлення з JOIN та WITH CHECK OPTION**

```sql
--Task6
CREATE VIEW loans_with_details AS
SELECT l.id, l.loan_date, l.return_date,
       b.title, r.last_name, r.first_name
FROM loans l
LEFT JOIN books b ON b.id = l.book_id
LEFT JOIN readers r ON r.id = l.reader_id;

CREATE OR REPLACE VIEW active_loans AS
SELECT id, book_id, reader_id, loan_date, return_date
FROM loans
WHERE return_date IS NULL
WITH CHECK OPTION;
```

Я створила представлення `loans_with_details`, яке об'єднує інформацію з трьох таблиць за допомогою `LEFT JOIN`.

Також перевірила додавання записів через представлення з декількома таблицями. PostgreSQL не дозволив виконати таку операцію.

Після цього я додала `WITH CHECK OPTION` до представлення `active_loans` та перевірила, що воно дозволяє додавати лише записи, які відповідають умові представлення.

### Контрольні запитання

**1. Чим відрізняється звичайне представлення від матеріалізованого?**

Звичайне представлення зберігає запит, а матеріалізоване зберігає результат запиту.

**2. Що відбувається, якщо під час INSERT через представлення не вказати деякі стовпці?**

Для них використовуються значення за замовчуванням або NULL, якщо це дозволено.

**3. Коли доцільно використовувати матеріалізовані представлення?**

Для збереження результатів складних запитів, щоб не виконувати їх щоразу заново.

**4. Чому не завжди можна додавати записи через представлення з JOIN?**

Тому що PostgreSQL не завжди може визначити, до якої таблиці потрібно додати запис.

**5. Для чого використовується WITH CHECK OPTION?**

Воно перевіряє, щоб нові або змінені записи відповідали умові представлення.

### Висновок

Під час практичної роботи я навчилася створювати та змінювати представлення у PostgreSQL, додавати записи через них, використовувати JOIN та створювати матеріалізовані представлення. Також ознайомилася з роботою `WITH CHECK OPTION` та закріпила навички написання SQL-запитів.
