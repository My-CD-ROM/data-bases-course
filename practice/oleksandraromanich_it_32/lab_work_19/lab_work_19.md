# Практика 19. Створення бази даних у PostgreSQL (PgAdmin)

**Варіант № 1 — Бібліотека**

**СУБД:** PostgreSQL (через pgAdmin)
**База даних:** `library_db`

---

## Завдання 1. Створення бази даних

У pgAdmin створено нову базу даних **`library_db`** (правий клік на Databases → Create → Database). Усі наступні команди виконувалися в **Query Tool**, відкритому саме на цій базі.

---

## Завдання 2. Переклад трьох CREATE TABLE

**Переклад із SQLite → PostgreSQL:**

| Особливість SQLite | Особливість PostgreSQL |
|---|---|
| `INTEGER PRIMARY KEY` | `INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY` |
| `TEXT` | `TEXT` (без змін) |
| `REAL` | `REAL` або `DOUBLE PRECISION` (у нас не використовується) |
| `PRAGMA foreign_keys = ON` | **не потрібна** — FK перевіряються завжди |

**Створення таблиць:**

```sql
CREATE TABLE books (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title TEXT NOT NULL,
    author TEXT NOT NULL,
    publication_year INTEGER,
    genre TEXT,
    copies_count INTEGER NOT NULL DEFAULT 1,
    UNIQUE (title, author)
);

CREATE TABLE readers (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    last_name TEXT NOT NULL,
    first_name TEXT NOT NULL,
    email TEXT UNIQUE,
    registration_date TEXT NOT NULL
);

CREATE TABLE loans (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id INTEGER NOT NULL,
    reader_id INTEGER NOT NULL,
    loan_date TEXT NOT NULL,
    return_date TEXT,
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE RESTRICT,
    FOREIGN KEY (reader_id) REFERENCES readers(id) ON DELETE CASCADE
);
```

**Ключові відмінності від SQLite:**
- `GENERATED ALWAYS AS IDENTITY` — сучасний спосіб автоінкременту в PostgreSQL (замість `INTEGER PRIMARY KEY` у SQLite або старішого `SERIAL`).
- `FOREIGN KEY` — обмеження перевіряються **завжди**, без `PRAGMA foreign_keys = ON`.
- Типи `TEXT` і `INTEGER` — однакові в обох СУБД.

---

## Завдання 3. Перенесення даних

**Порядок перенесення:** спочатку `books` і `readers` (таблиці-виміри), потім `loans` (фактова таблиця) — щоб зовнішні ключі одразу знаходили свої рядки.

**Експорт із SQLite:**
У DB Browser for SQLite → File → Export → Table(s) as CSV file → з рядком заголовків.

- `books.csv` — усі 23 рядки (22 спочатку + «Чорний обеліск» з Практики 7).
- `readers.csv` — 6 рядків.
- `loans.csv` — 6 рядків (після видалень у Практиці 6).

**Імпорт у PostgreSQL:**
У pgAdmin → правий клік на таблиці → Import/Export Data → режим Import → формат CSV → на вкладці Options → Header ✅.

- `books` → імпортовано 23 рядки.
- `readers` → імпортовано 6 рядків.
- `loans` → імпортовано 6 рядків.

> **Примітка щодо згенерованого стовпця (Практика 18):** у `books` був згенерований стовпець `total_value` (VIRTUAL). При експорті в CSV він **не потрапив** (бо SQLite експортує лише фізичні колонки, а VIRTUAL не зберігається). При імпорті в PostgreSQL його не було серед колонок — тому `CREATE TABLE books` його не містить. Це коректно: PostgreSQL міг би оголосити його як `GENERATED ALWAYS AS (copies_count * 100) STORED`, але для спрощення ми не включали його.

---

## Завдання 4. Виправлення лічильника id

Після імпорту лічильники `id` у PostgreSQL **не знають**, які значення вже зайняті (бо `IDENTITY` починає з 1, а в таблицях уже є `id` від 1 до 23). Без виправлення наступний `INSERT` без явного `id` спробував би вставити `id = 1`, що призвело б до помилки `duplicate key value violates unique constraint`.

**Виправлення:**

```sql
SELECT setval(pg_get_serial_sequence('books', 'id'), (SELECT MAX(id) FROM books));
SELECT setval(pg_get_serial_sequence('readers', 'id'), (SELECT MAX(id) FROM readers));
SELECT setval(pg_get_serial_sequence('loans', 'id'), (SELECT MAX(id) FROM loans));
```

**Перевірка — вставка нового рядка без явного `id`:**

```sql
INSERT INTO books (title, author, publication_year, genre, copies_count)
VALUES ('Нова книга', 'Новий автор', 2024, 'роман', 5);
```

**Результат:** вставка виконалася успішно, новий рядок отримав `id = 24` (продовження нумерації, а не `id = 1`).

---

## Завдання 5. Перевірка цілісності перенесення

**Порівняння `COUNT(*)` до і після перенесення:**

| Таблиця | SQLite (до) | PostgreSQL (після) | Збіг? |
|---|---|---|---|
| `books` | 23 | 23 | ✅ |
| `readers` | 6 | 6 | ✅ |
| `loans` | 6 | 6 | ✅ |

> Після тестового `INSERT` (Завдання 4) у `books` стало **24** рядки (23 + 1 тестовий).

**Свідома помилка — INSERT із неіснуючим зовнішнім ключем:**

```sql
INSERT INTO loans (book_id, reader_id, loan_date, return_date)
VALUES (9999, 1, '2025-06-02', NULL);
```

**Точний текст помилки PostgreSQL (скопійовано з pgAdmin):**

```
ERROR: insert or update on table "loans" violates foreign key constraint "loans_book_id_fkey"
DETAIL: Key (book_id)=(9999) is not present in table "books".
```

**Що це означає:** PostgreSQL перевірив зовнішній ключ `book_id → books.id` і не знайшов рядка з `id = 9999` у `books`. Вставка відхилена — це та сама перевірка цілісності, яку в SQLite треба було вмикати через `PRAGMA foreign_keys = ON`, а в PostgreSQL вона працює **завжди**.

---

## Контрольні питання

### 1. Чим PostgreSQL як клієнт-серверна СУБД відрізняється від SQLite і яка в ньому ієрархія об'єктів?

**SQLite** — це **вбудована (embedded) файлова СУБД**. Вона не має окремого серверного процесу: кожен клієнт (наприклад, DB Browser) відкриває файл `.db` напряму й читає/пише його. Уся база — один файл на диску.

**PostgreSQL** — це **клієнт-серверна СУБД**. Вона працює як окремий серверний процес (демон `postgres`), до якого клієнти (pgAdmin, `psql`, застосунки) підключаються через мережу (TCP/IP або Unix-сокет). Дані зберігаються в **кластері** (директорія з файлами), але клієнт не працює з файлами напряму — він надсилає SQL-запити серверу, а сервер повертає результат.

**Ієрархія об'єктів у PostgreSQL:**

```
Кластер (Cluster)
└── База даних (Database) — library_db
    ├── Схема (Schema) — public (за замовчуванням)
    │   ├── Таблиця (Table) — books, readers, loans
    │   ├── Індекс (Index)
    │   ├── Функція (Function)
    │   ├── Тригер (Trigger)
    │   └── ...
    ├── Роль (Role) — користувачі
    ├── Табличний простір (Tablespace) — фізичне розташування
    └── ...
```

**Ключові відмінності:**
- SQLite: **1 база = 1 файл**, без понять «схема» чи «роль».
- PostgreSQL: **1 сервер = багато баз**, кожна база = **набір схем** (зазвичай `public`), схема = **набір таблиць/індексів/функцій**. Схема дозволяє групувати об'єкти (наприклад, `public.books`, `archive.books`).

### 2. Чому саме GENERATED ALWAYS AS IDENTITY, а не старіший SERIAL, обрано як основний спосіб автоінкременту в цьому курсі і чим вони відрізняються по суті?

**`GENERATED ALWAYS AS IDENTITY`** — це **стандарт SQL:2003** (з 2003 року), а `SERIAL` — **застарілий синтаксис PostgreSQL** (залишений для сумісності).

**Ключові відмінності:**

| Властивість | `GENERATED ALWAYS AS IDENTITY` | `SERIAL` |
|---|---|---|
| Стандарт | SQL:2003 (міжнародний) | PostgreSQL-специфічний |
| Оголошення | `id INTEGER GENERATED ALWAYS AS IDENTITY` | `id SERIAL` |
| Фізичний тип | `INTEGER` (або `BIGINT`) | `INTEGER` (або `BIGSERIAL`) |
| Створення послідовності | Автоматично, «під капотом» | Теж автоматично, але **явно видно** як окремий об'єкт `books_id_seq` |
| Можливість обійти | **Ні** (спроба вставити `id = 5` вручну — помилка) | **Так** (можна вставити явне значення) |
| Можливість «скинути» | `ALTER TABLE ... RESTART IDENTITY` | `setval()` або `ALTER SEQUENCE` |
| Продуктивність | Однакова | Однакова |
| Читабельність | Вища (стандарт) | Нижча (специфіка PostgreSQL) |

**Чому `GENERATED ALWAYS AS IDENTITY`:**
1. **Стандарт SQL** — переносимо між СУБД (не тільки PostgreSQL).
2. **Безпечніше** — `ALWAYS` забороняє вручну вставляти значення в `id`, що запобігає конфліктам.
3. **Читабельніше** — видно, що `id` — ідентифікатор, а не «серійний номер».
4. **Сучасний синтаксис** — PostgreSQL сам рекомендує `IDENTITY` замість `SERIAL` у документації.

**Коротко:** `SERIAL` працює, але це «спадщина». `IDENTITY` — сучасний стандарт, який робить те саме, але безпечніше й зрозуміліше.

### 3. Чому таблиці-виміри потрібно перенести (і створити, і заповнити даними) перед фактовою таблицею, а не в довільному порядку?

**Тому що фактова таблиця посилається на таблиці-виміри через зовнішні ключі.** Якщо спробувати вставити рядок у `loans` до того, як у `books` і `readers` з'являться відповідні `id`, PostgreSQL відхилить вставку з помилкою:

```
ERROR: insert or update on table "loans" violates foreign key constraint "loans_book_id_fkey"
DETAIL: Key (book_id)=(1) is not present in table "books".
```

**Правильний порядок:**
1. **Створити** всі три таблиці (структуру) — тут порядок не критичний, бо `FOREIGN KEY` ще не перевіряється, поки немає даних.
2. **Заповнити** `books` і `readers` (таблиці-виміри).
3. **Заповнити** `loans` (фактову) — тепер зовнішні ключі знайдуть свої рядки.

**Наслідок неправильного порядку:** якщо спочатку заповнити `loans`, кожен рядок отримає помилку «ключа не знайдено». Доведеться або відкладати вставку `loans`, або спочатку вставляти «фальшиві» рядки в `books`/`readers` і потім їх замінювати — що складно й ризиковано.

**Аналогія:** спочатку треба створити «довідники» (книги, читачі), а потім — «журнал» (видачі), бо журнал посилається на довідники.

### 4. Що сталося б, якби завдання 4 (виправлення лічильника) пропустити, і на якому саме кроці це призвело б до помилки?

**Після імпорту даних** у `books` уже є рядки з `id` від 1 до 23. Але **лічильник `IDENTITY`** (внутрішня послідовність PostgreSQL) **не знає** про ці `id` — він починає з 1, бо при імпорті CSV PostgreSQL явно вставив `id` з файлу, але не оновив послідовність.

**Що станеться без `setval`:**
При спробі вставити новий рядок **без явного `id`**:

```sql
INSERT INTO books (title, author, publication_year, genre, copies_count)
VALUES ('Нова книга', 'Новий автор', 2024, 'роман', 5);
```

PostgreSQL спробує взяти наступне значення з послідовності — **`id = 1`**. Але `id = 1` уже є (з імпорту!). Виникне помилка:

```
ERROR: duplicate key value violates unique constraint "books_pkey"
DETAIL: Key (id)=(1) already exists.
```

**Коли це станеться:** на першому ж `INSERT` без явного `id` — тобто в Завданні 4, коли ми перевіряємо, що лічильник працює. Без `setval` перевірка провалилася б.

**Чому `setval` допомагає:** `setval(pg_get_serial_sequence('books', 'id'), MAX(id))` каже послідовності: «наступне значення має бути `MAX(id) + 1`». Тоді новий `INSERT` отримає `id = 24` — і конфлікту не буде.

### 5. Для чого потрібні pgAdmin і Query Tool і аналогами яких інструментів DB Browser for SQLite вони є?

**pgAdmin** — це **графічний клієнт для PostgreSQL**. Він дозволяє:
- Підключатися до сервера PostgreSQL (як DB Browser підключається до файлу `.db`).
- Переглядати структуру баз (дерево об'єктів: бази → схеми → таблиці).
- Виконувати SQL-запити, переглядати результати.
- Керувати користувачами, правами, індексами, тригерами.

**Query Tool** — це **вбудований SQL-редактор** у pgAdmin. Він дозволяє:
- Писати SQL-скрипт.
- Виконувати його (F5).
- Бачити результати в нижній панелі (як у DB Browser → Execute SQL).
- Зберігати скрипт у файл `.sql`.

**Аналоги в DB Browser for SQLite:**

| pgAdmin | DB Browser for SQLite |
|---|---|
| pgAdmin (програма) | DB Browser for SQLite (програма) |
| Connection to Server | Open Database (відкриття `.db`) |
| Object Browser (дерево) | Database Structure (вкладка з таблицями) |
| Query Tool | Execute SQL (вкладка з полем для запитів) |
| Data Output | Browse Data / Results of the last executed statements |
| Import/Export Data | File → Import / File → Export |

**Головна різниця:** pgAdmin підключається до **сервера** (через хост, порт, логін, пароль), а DB Browser — до **файлу** (через шлях до `.db`). Але принцип роботи з SQL однаковий: є дерево об'єктів, є поле для запитів, є результати внизу.

### 6. Чому після перенесення бази в PostgreSQL для перевірки зовнішніх ключів більше не потрібна команда PRAGMA foreign_keys?

**Тому що в PostgreSQL зовнішні ключі перевіряються завжди — за замовчуванням.**

У **SQLite** історично склалося так, що `FOREIGN KEY` не перевіряються, поки не виконаєш `PRAGMA foreign_keys = ON`. Це було зроблено для сумісності зі старими версіями (коли FK взагалі не було). Тому в кожному скрипті для SQLite ми писали `PRAGMA foreign_keys = ON;` на початку — інакше вставка рядка з неіснуючим `book_id` пройшла б без помилки.

У **PostgreSQL** такого «перемикача» немає. `FOREIGN KEY` — це **вбудоване обмеження цілісності**, яке перевіряється **на кожному `INSERT`, `UPDATE`, `DELETE`** автоматично. Якщо спробувати вставити рядок із неіснуючим зовнішнім ключем — PostgreSQL відхилить операцію з помилкою `violates foreign key constraint` (як ми бачили в Завданні 5). Жодного `PRAGMA` чи іншого налаштування не потрібно.

**Коротко:** у SQLite FK — «опціональні», треба вмикати вручну. У PostgreSQL FK — «обов'язкові», працюють завжди. Це одна з переваг PostgreSQL: менше шансів забути ввімкнути перевірку.