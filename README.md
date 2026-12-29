# CloudTasks начальный проект

Это готовый проверочный сервер занятия №2. Создание собственного сервера предусмотрено занятием №4. Запускать команды из корня проекта.

```bash
python -m pip install -r requirements-lock.txt
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

В другом терминале: `curl http://127.0.0.1:8000/health`. Ожидается `{"status":"ok"}`. В Codespaces открыть порт 8000 через панель Ports; проверить `/`, `/health`, `/docs`. URL Codespaces не является постоянным production-развёртыванием.

Преподаватель: опубликовать этот каталог как шаблонный репозиторий, выполнить облачную приёмку из спецификации. Файл compose.lab.yml предназначен только для пробы PostgreSQL; переменная LAB_DB_PASSWORD должна быть задана до запуска. Не хранить пароль в репозитории.
## Структура приложения

| Файл | Назначение |
|---|---|
| app/main.py | Создание FastAPI и подключение маршрутов |
| app/api/routes.py | Обработчики HTTP-запросов |
| docs/architecture.md | Описание архитектуры приложения |

## Запуск

```bash
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

## Исследование HTTP-запросов

Модуль app/api/http_lab.py содержит учебные обработчики
GET, POST, PUT и DELETE.

Запуск приложения:

```bash
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

Примеры запросов:

```bash
curl http://127.0.0.1:8000/lab/message

curl -X POST http://127.0.0.1:8000/lab/message -H 'Content-Type: application/json' --data '{"text":"hello"}'
```

Учебные обработчики не сохраняют данные.

## Исследование HTTP-запросов

Модуль app/api/http_lab.py содержит учебные обработчики
GET, POST, PUT и DELETE.

Запуск приложения:

```bash
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

Примеры запросов:

```bash
curl http://127.0.0.1:8000/lab/message

curl -X POST http://127.0.0.1:8000/lab/message -H 'Content-Type: application/json' --data '{"text":"hello"}'
```

Учебные обработчики не сохраняют данные.

## Состояние проекта

Второй модуль завершён. Реализована HTTP-лаборатория
и REST API управления задачами.

Данные хранятся в оперативной памяти.
Следующий этап — подключение PostgreSQL.

## REST API задач

Документация: [Контракт API](docs/api-tasks.md).
Задачи хранятся в оперативной памяти.
## Постоянное хранение данных

Версия CloudTasks: 0.3.0.

Приложение подключено к PostgreSQL через SQLAlchemy.
Структура управляется Alembic, миграция 001_stage14.

Параметры подключения задаются переменными окружения:
LAB_DB_PASSWORD, DB_HOST, DB_PORT, DB_USER, DB_NAME.

Пароль не хранится в репозитории.

CRUD, валидация и сохранность данных после перезапуска
проверены. Аутентификация будет реализована позднее.