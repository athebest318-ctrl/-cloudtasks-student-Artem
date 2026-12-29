# Практическая работа №8 (занятие 16)
## Подключение FastAPI-приложения к базе данных PostgreSQL

| Параметр | Значение |
|---|---|
| Выполнил | Дьяченко Артем |
| Дата проверки | 29.12.2026 |
| Репозиторий | https://github.com/athebest318-ctrl/-cloudtasks-student-Artem |
| Ветка | feature/module03-db-api |
| Версия CloudTasks | 0.3.0 |
| Среда | GitHub Codespaces, Python 3.12.11 |
| База данных | PostgreSQL, cloudtasks |
| ORM | SQLAlchemy 2.0.36 |
| Миграции | Alembic 1.14.0 |

## 1. Цель работы

Подключить существующий REST API CloudTasks к PostgreSQL через SQLAlchemy вместо хранения задач в словаре Python. Принять существующую структуру базы под управление Alembic, сохранить данные предыдущего этапа и проверить хранение задач после повторного запуска приложения и базы данных.

## 2. Реализация

| Компонент | Назначение |
|---|---|
| app/db/session.py | Подключение к PostgreSQL, создание Engine и сессий для запросов |
| app/db/base.py | Базовый класс ORM-моделей |
| app/models/user.py, app/models/task.py | Представление таблиц users и tasks |
| app/schemas/task.py | Модели входных и выходных данных |
| app/services/tasks.py | CRUD, транзакции, поиск и фильтрация задач |
| app/api/tasks.py | HTTP-маршруты и передача сессии сервисному слою |
| migrations/versions/001_stage14.py | Исходная миграция схемы |
| requirements-db.txt | Зависимости SQLAlchemy, Alembic и psycopg |

В requirements-lock.txt подключён requirements-db.txt. Параметры подключения передаются через переменные окружения. Пароль базы не хранится в отчёте и программном коде. На данном этапе задачи создаются для существующего учебного пользователя student01@example.invalid с id=1.

## 3. Миграции и структура БД

Структура базы включает таблицы users и tasks. Между ними реализована связь один ко многим через внешний ключ tasks.owner_id. Alembic управляет версией схемы без удаления существующих таблиц.

Команды проверки:

```bash
python -m alembic current
python -m alembic check
```

Фактический вывод:

```text
001_stage14 (head)
No new upgrade operations detected.
```

Это подтверждает принятие исходной миграции и отсутствие обнаруженных Alembic расхождений между текущей схемой и ORM-моделями.

## 4. Контракт REST API версии 0.3.0

| Метод | Маршрут | Назначение | Код по контракту |
|---|---|---|---:|
| GET | /tasks | Список задач, фильтр status | 200 |
| GET | /tasks/{task_id} | Получение отдельной задачи | 200 |
| POST | /tasks | Создание задачи | 201 |
| PUT | /tasks/{task_id} | Полная замена редактируемых полей | 200 |
| DELETE | /tasks/{task_id} | Удаление задачи | 204 |

TaskInput содержит title, description, status, priority, due_date. TaskOut дополнительно возвращает id, owner_id, created_at, updated_at. При изменении задачи сохраняются её идентификатор, владелец и дата создания; updated_at обновляется.

| Код ошибки | Причина |
|---|---|
| 422 | Запрос не прошёл валидацию |
| 404 | Запрошенная задача отсутствует |
| 409 | Нарушено ограничение базы данных |
| 503 | Отсутствует необходимый демонстрационный профиль |

Сервис использует SQLAlchemy Session и commit для записи изменений; при нарушении ограничения выполняется rollback. Внешний ключ проверяет существование владельца, но не предоставляет авторизацию. Проверка прав пользователя относится к следующей практике.

## 5. Фактическая проверка API

В Swagger выполнен POST /tasks:

```json
{
  "title": "  Подключить PostgreSQL  ",
  "description": "Проверка постоянного хранения",
  "priority": "high",
  "due_date": "2026-12-01"
}
```

Получен HTTP 201 Created. Сервер удалил пробелы по краям названия, присвоил идентификатор, owner_id=1 и даты создания и обновления. Значение status по умолчанию — new, priority — high. Результат подтверждён снимком Swagger.

Отдельно через GET /tasks/9 получен HTTP 200 OK. Контрольная задача:

```json
{
  "title": "Проверить PostgreSQL",
  "description": "",
  "status": "in_progress",
  "priority": "normal",
  "due_date": null,
  "id": 9,
  "owner_id": 1,
  "created_at": "2026-12-29T11:12:59.585375Z",
  "updated_at": "2026-12-29T11:12:59.601533Z"
}
```

Контракт остальных операций описан по реализованному коду и docs/api-tasks.md. Отдельные сохранённые результаты HTTP-проверок PUT, DELETE, фильтрации и ошибок 422/404/409 именно на версии 0.3.0 в имеющихся материалах отсутствуют; непроверенные HTTP-коды не выдаются за фактические наблюдения.

## 6. Проверка постоянного хранения

API запускался командой:

```bash
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

До перезапуска выполнено GET /tasks/9 и сохранён полный JSON в /tmp/p08-before.json. Сервер остановлен через Ctrl+C и запущен повторно. После перезапуска получен HTTP 200 и JSON сохранён в /tmp/p08-after.json.

Сравнение выполнено через Python:

```python
assert before == after
```

Фактический результат:

```text
PASS: все поля задачи сохранились после перезапуска
```

Также выполнено SQL-чтение строки через контейнер PostgreSQL:

```bash
docker compose -f compose.lab.yml exec -T db psql -U cloudtasks -d cloudtasks -c "SELECT * FROM tasks WHERE id=9;"
```

| Поле | До и после перезапуска |
|---|---|
| id | 9 |
| title | Проверить PostgreSQL |
| description | Пустая строка |
| status | in_progress |
| priority | normal |
| due_date | NULL |
| owner_id | 1 |
| created_at | 2026-12-29 11:12:59.585375+00 |
| updated_at | 2026-12-29 11:12:59.601533+00 |

Выполнен перезапуск PostgreSQL:

```bash
docker compose -f compose.lab.yml restart db
docker compose -f compose.lab.yml exec -T db pg_isready -U cloudtasks -d cloudtasks
```

Получено: /var/run/postgresql:5432 - accepting connections.

Сравнение SQL-снимков до и после перезапуска:

```bash
diff -s /tmp/p08-sql-before.log /tmp/p08-sql-after.log
```

Фактический вывод:

```text
Files /tmp/p08-sql-before.log and /tmp/p08-sql-after.log are identical
```

После повторного запуска API снова получен HTTP 200 на GET /tasks/9 и прежнее содержимое задачи. Постоянное хранение подтверждено отдельно на уровне PostgreSQL и HTTP API. Том базы не удалялся.

## 7. Устранение ошибок при проверке

| Проблема | Действие и результат |
|---|---|
| Порт 8000 уже занят | Найден ранее запущенный Uvicorn; после остановки процесса приложение запущено снова |
| HTTP 401 от туннеля Codespaces при использовании Swagger | Обновлена страница; повторный POST вернул 201 |
| Отсутствует LAB_DB_PASSWORD в новом терминале | Для выполнения SQL требуется повторно задать переменную окружения |
| curl не подключился к остановленному API | После запуска Uvicorn запрос вернул 200 |

## 8. Подтверждения

| Файл | Содержание |
|---|---|
| db-api-crud.png | Результат POST /tasks: 201, серверные поля задачи; дополнительное подтверждение миграции 001_stage14 |
| db-api-persistence.png | Сравнение SQL до и после перезапуска, готовность PostgreSQL, GET /tasks/9: 200 |

## 9. Вывод

CloudTasks версии 0.3.0 подключён к PostgreSQL через SQLAlchemy. Существующая структура принята под управление Alembic. Реализованы операции REST API с постоянным хранением. Создание задачи через Swagger и чтение контрольной задачи подтверждены HTTP-ответами. После перезапуска API и PostgreSQL контрольная задача id=9 сохранилась вместе со своим владельцем, статусом, приоритетом и временными метками.
