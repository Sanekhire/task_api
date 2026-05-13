# Инструкции для агентов

## Проект

Rails API-only модуль трекера задач для медицинской информационной системы.

Ключевые сущности:

- `User` — владелец своих задач и событий.
- `Task` — шаблон/описание задачи.
- `TaskEvent` — материализованное календарное событие и историческая запись.
- `RecurrenceRule` — правило повторяемости.
- `Tag` и `TaskTag` — теги задач.

## Обязательные локальные инструкции

- Если существует `tmp/AGENTS.md`, новый агент должен прочитать его перед выполнением задачи.
- Перед удалением файлов нужно спрашивать разрешение.
- Не изменять системные файлы.
- `README.md` и `AGENTS.md` заполнять только на основании изменений, которые уже зафиксированы commit.
- `HISTORY.md` вести как краткий журнал общения, решений, проверок и commit.

## Архитектура

- Controllers должны оставаться тонкими: authentication, authorization, params, вызов query/service object, render.
- Authorization через Pundit; списки обязательно через `policy_scope`.
- Ответы сериализуются через `jsonapi-serializer`.
- Сложное чтение календарного окна находится в `Tasks::WindowQuery`.
- Бизнес-сценарии находятся в `app/services`.
- Не создавать один общий `TaskManager`; добавлять сервисы только для сценариев с логикой или побочными эффектами.

## Доменное поведение

- `TaskEvent` копирует данные из `Task` при materialization.
- Изменение `RecurrenceRule` не меняет уже созданные `TaskEvent`.
- Перенос `TaskEvent.scheduled_at` разрешен только внутри той же даты `Europe/Moscow`.
- Уникальность события защищена индексом `task_id + date(scheduled_at)` в московской календарной зоне.
- Обычный API не удаляет исторические `TaskEvent`; используется status `cancelled`.
- `Task` с историческими событиями архивируется вместо физического удаления.

## Команды

```bash
bundle install
bin/rails db:prepare db:seed
bundle exec rubocop
RAILS_ENV=test bundle exec rspec
RAILS_ENV=test bundle exec rails rswag:specs:swaggerize
docker compose up --build
```

## Документация

- Swagger UI: `/api-docs`.
- OpenAPI artifact: `openapi/v1/openapi.yaml`.
- Пользовательская документация находится в `README.md`.
