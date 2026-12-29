# Практическая работа №5
## Разработка REST API задач CloudTasks

Выполнил: Дьяченко Артем
Дата повторной проверки: 29.12.2026
Репозиторий: https://github.com/athebest318-ctrl/-cloudtasks-student-Artem

## Цель работы

Разработать и проверить REST API управления задачами,
используя FastAPI, Pydantic и хранение данных в памяти.

## Реализация

Созданы модели TaskInput и TaskOut.
Реализованы операции CRUD и фильтрация по статусу.
Идентификаторы задач назначаются сервером.
Прежние маршруты приложения сохранены.

## Фактические результаты испытаний

| Запрос | HTTP-код | Тело ответа |
|---|---|---|
| GET /health | 200 | {"status":"ok"} |
| GET /tasks | 200 | [] |
| POST /tasks | 201 | {"title":"Подготовить отчёт Артема","description":"Проверка REST API","status":"new","priority":"high","id":1} |
| POST /tasks | 201 | {"title":"Изучить PostgreSQL","description":"","status":"new","priority":"normal","id":2} |
| GET /tasks/1 | 200 | {"title":"Подготовить отчёт Артема","description":"Проверка REST API","status":"new","priority":"high","id":1} |
| PUT /tasks/1 | 200 | {"title":"Подготовить отчёт Артема","description":"Проверка завершена","status":"done","priority":"high","id":1} |
| GET /tasks?status=done | 200 | [{"title":"Подготовить отчёт Артема","description":"Проверка завершена","status":"done","priority":"high","id":1}] |
| POST /tasks | 422 | {"detail":[{"type":"string_too_short","loc":["body","title"],"msg":"String should have at least 1 character","input":"","ctx":{"min_length":1}}]} |
| POST /tasks | 422 | {"detail":[{"type":"extra_forbidden","loc":["body","id"],"msg":"Extra inputs are not permitted","input":77}]} |
| POST /tasks | 422 | {"detail":[{"type":"literal_error","loc":["body","status"],"msg":"Input should be 'new', 'in_progress' or 'done'","input":"invalid","ctx":{"expected":"'new', 'in_progress' or 'done'"}}]} |
| GET /tasks/0 | 422 | {"detail":[{"type":"greater_than","loc":["path","task_id"],"msg":"Input should be greater than 0","input":"0","ctx":{"gt":0}}]} |
| DELETE /tasks/1 | 204 | Нет тела ответа |
| GET /tasks/1 | 404 | {"detail":"Task not found"} |
| GET /tasks | 200 | [{"title":"Изучить PostgreSQL","description":"","status":"new","priority":"normal","id":2}] |

## Собственный сценарий фильтрации

Созданы две задачи: подготовка отчёта и изучение PostgreSQL.
Первая задача переведена в статус done, вторая осталась new.
Фильтр status=done вернул завершённую задачу и исключил незавершённую.

## Проверка валидации

Пустое название, лишнее поле id, недопустимый статус
и неположительный идентификатор отклонены с кодом 422.

## Контракт API

Подробное описание: [docs/api-tasks.md](../docs/api-tasks.md).

## Вывод

Операции CRUD, фильтрация, серверная генерация ID
и валидация данных успешно проверены.
## Проверка перезапуска

| Состояние | HTTP-код | Результат |
|---|---|---|
| До перезапуска | 200 | Непустой список задач |
| После перезапуска | 200 | [] |

Задачи исчезают после перезапуска, поскольку хранятся
в оперативной памяти, а не в базе данных.