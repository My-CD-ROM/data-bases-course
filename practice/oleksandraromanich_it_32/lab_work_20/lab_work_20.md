# Практика 20. Створення та застосування Views у PostgreSQL

**Варіант 1: Бібліотека** (`books`, `readers`, `loans`), база `library_db`.

## Завдання 1. Подання-фільтр

```sql
CREATE VIEW books_available AS
SELECT id, title, author, copies_count
FROM books
WHERE copies_count > 0;
```

Подання показує лише книги, яких зараз є хоча б один примірник. Без нього в кожному запиті «що можна видати читачеві» довелося б повторювати `SELECT ... FROM books WHERE copies_count > 0` (і не забути умову). Подання дає цьому запиту ім'я: достатньо `SELECT * FROM books_available`. Якщо правило «в наявності» зміниться, його правлять в одному місці.

## Завдання 2. Подання завжди актуальне

До `INSERT` у `books_available` було 6 рядків, після `INSERT INTO books (... 'Чорна рада' ... copies_count = 3)` стало 7. Жодних додаткових команд між ними не було. Новий рядок з'явився одразу, бо подання не зберігає даних: кожен `SELECT` з нього виконує збережений запит над поточним станом `books`.

## Завдання 3. Запис через просте подання

```sql
INSERT INTO books_available (title, author, copies_count)
VALUES ('Вершники', 'Юрій Яновський', 2);
```

Подання засноване на одній таблиці, без `JOIN` і агрегатів, тому PostgreSQL виконав `INSERT` автоматично, перенаправивши його в `books`. Перевірка в `books`: рядок є (`id = 10`), `copies_count = 2`, а `publication_year` і `genre`, яких немає в `SELECT` подання, отримали `NULL`.

Пояснення: `INSERT` через просте подання перетворюється на `INSERT` в базову таблицю лише з тими колонками, які передано явно. Решта колонок отримують свій `DEFAULT` з базової таблиці, а якщо його немає, то `NULL`. Умова `WHERE` подання нічого не підставляє: вона лише фільтрує рядки при читанні, і значення з неї не виводяться.

## Завдання 4. Матеріалізоване подання і REFRESH

| Момент | `books_available` (VIEW) | `books_available_mat` (MATERIALIZED VIEW) |
|---|---|---|
| одразу після створення матеріалізованого | 8 | 8 |
| після `INSERT` нової книги («Тигролови»), до `REFRESH` | 9 | **8** |
| після `REFRESH MATERIALIZED VIEW` | 9 | **9** |

Матеріалізоване подання «підхопило» нові дані лише в момент виконання `REFRESH MATERIALIZED VIEW books_available_mat`. До цього воно показувало знімок на момент створення.

## Завдання 5. CREATE OR REPLACE VIEW

```sql
CREATE OR REPLACE VIEW books_available AS
SELECT id, title, author, copies_count, genre
FROM books
WHERE copies_count > 0;
```

Колонку `genre` додано в кінець списку, `DROP VIEW` не потрібен. `SELECT * FROM books_available` тепер повертає п'ять колонок. Нову колонку можна додавати лише в кінець: PostgreSQL не дозволяє змінювати порядок чи назви наявних колонок через `CREATE OR REPLACE VIEW`.

## Завдання 6. Які подання можна змінювати

**Подання з JOIN:**

```sql
CREATE VIEW loans_details AS
SELECT l.id, b.title, r.last_name, l.loan_date, l.return_date
FROM loans l
JOIN books b ON b.id = l.book_id
JOIN readers r ON r.id = l.reader_id;

INSERT INTO loans_details (title, last_name, loan_date) VALUES ('Кобзар', 'Мороз', CURRENT_DATE);
```

Точний текст помилки:

```
ERROR:  cannot insert into view "loans_details"
DETAIL:  Views that do not select from a single table or view are not automatically updatable.
HINT:  To enable inserting into the view, provide an INSTEAD OF INSERT trigger or an unconditional ON INSERT DO INSTEAD rule.
```

**WITH CHECK OPTION:**

```sql
CREATE OR REPLACE VIEW books_available AS
SELECT id, title, author, copies_count, genre
FROM books
WHERE copies_count > 0
WITH CHECK OPTION;
```

- `INSERT ... copies_count = 2` пройшов (рядок відповідає `copies_count > 0`);
- `INSERT ... copies_count = 0` відхилено:

```
ERROR:  new row violates check option for view "books_available"
DETAIL:  Failing row contains (13, Книга без примірників, Невідомий автор, null, інше, 0).
```

Перший рядок задовольняє умову `WHERE` подання, тож після запису він був би в ньому видимий. Другий не задовольняє: без `WITH CHECK OPTION` він потрапив би в `books`, але одразу зник би з подання. З опцією PostgreSQL перевіряє кожен рядок, записуваний через подання, і відхиляє той, що «випав би» з нього. Перевірка в `books` підтверджує: рядок (а) є, рядка (б) немає.

## Відповіді на контрольні питання

**1. Чому звичайному поданню не потрібне власне сховище, а матеріалізованому потрібне?**
Звичайне подання зберігає лише текст запиту й щоразу виконує його над базовими таблицями. Матеріалізоване фізично зберігає результат запиту як знімок на диску. Тому воно займає місце, не змінюється само й оновлюється лише через `REFRESH`.

**2. Чому колонка поза `SELECT` подання отримала `NULL`/`DEFAULT`, а не значення з умови `WHERE`?**
`WHERE` лише відбирає рядки при читанні й не є джерелом значень для запису. `INSERT` через подання передає в базову таблицю тільки вказані колонки, решта отримують `DEFAULT` або `NULL`.

**3. Сценарій, де матеріалізоване подання доречніше (бібліотека).**
Місячний звіт «найпопулярніші книги»: агрегат `loans` з `JOIN` до `books` і `GROUP BY` по всій історії видач, який дорогий на великих обсягах. Звіт дивляться часто, а актуальності «до секунди» не вимагають. Тому його рахують один раз (наприклад, уночі через `REFRESH MATERIALIZED VIEW`), а читачі й бібліотекарі швидко читають готовий знімок. Для «книги в наявності просто зараз» потрібне звичайне подання: застарілі дані тут шкодять.

**4. Чому через подання з `JOIN` не можна `INSERT`, а з однієї таблиці можна?**
Рядок подання з `JOIN` складається з даних кількох таблиць, і PostgreSQL не може однозначно вирішити, у які таблиці й з якими ключами записувати нові рядки. Подання з однієї таблиці (без агрегатів, `DISTINCT`, `GROUP BY` тощо) відображається на неї напряму, тому запис виконується автоматично.

**5. Що змінює `WITH CHECK OPTION` і від якої помилки захищає?**
Воно змушує PostgreSQL перевіряти, чи відповідає умові `WHERE` подання кожен рядок, що вставляється або оновлюється через нього. Захищає від ситуації, коли запис через подання «непомітно» створює або змінює рядок так, що він сам зникає з подання (наприклад, книга з `copies_count = 0` у поданні «в наявності»).