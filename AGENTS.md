# Инструкции для агентов

## Проект

Rails API-only модуль трекера задач для медицинской информационной системы.

Ключевые сущности:

- `User` — владелец своих задач и событий.
- `Task` — шаблон/описание задачи.
- `TaskEvent` — материализованное календарное событие и историческая запись.
- `RecurrenceRule` — правило повторяемости.
- `Tag` и `TaskTag` — теги задач.
- Solid Queue — выполнение фоновых и recurring задач генерации/обновления `TaskEvent`.

## Обязательные локальные инструкции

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
- Плановые фоновые сценарии оформлять отдельными `ApplicationJob` и подключать через `config/recurring.yml`.

## Доменное поведение

- `TaskEvent` копирует данные из `Task` при materialization.
- Изменение `RecurrenceRule` не меняет уже созданные `TaskEvent`.
- Для recurring tasks `RecurrenceRule.starts_on` задает начало генерации; если он пустой, начало берется от даты создания `Task`.
- `Task.scheduled_at` является верхним пределом генерации `TaskEvent` и не должен превышаться.
- Поля `Task` можно корректировать только в статусе `new`; смена статуса выполняется отдельным status endpoint.
- Поля `TaskEvent` можно корректировать только в статусе `planned`; смена статуса выполняется отдельным status endpoint.
- Перенос `TaskEvent.scheduled_at` разрешен только внутри той же даты `Europe/Moscow`.
- Уникальность события защищена индексом `task_id + date(scheduled_at)` в московской календарной зоне.
- Обычный API не удаляет исторические `TaskEvent`; используется status `cancelled`.
- `Task` с историческими событиями архивируется вместо физического удаления.
- Публичные endpoints регистрации пользователя и выдачи JWT являются тестовым вариантом авторизации; публичная регистрация принимает только `email`.
- `TaskEvents::MaterializeMissedJob` запускается каждый день в `00:00` и отмечает просроченные события как `missed`.
- `TaskEvents::MaterializeWindowJob` запускается каждое воскресенье в `00:00` и генерирует `TaskEvent` согласно rolling window планирования.

## Команды

```bash
bundle install
bin/rails db:prepare db:seed
bundle exec rubocop
RAILS_ENV=test bundle exec rspec
RAILS_ENV=test bundle exec rails rswag:specs:swaggerize
docker compose up --build
```

В Docker Compose PostgreSQL публикуется на порту хоста `5433`, внутренний порт контейнера остается `5432`.
Docker entrypoint web-контейнера при запуске Rails server выполняет pending migrations, если они есть.
В development используется отдельная база Solid Queue `task_api_development_queue`.
Web-контейнер Docker Compose запускает Solid Queue supervisor внутри Puma через `SOLID_QUEUE_IN_PUMA=true`.

## Документация

- Swagger UI: `/api-docs`.
- OpenAPI artifact: `openapi/v1/openapi.yaml`.
- Пользовательская документация находится в `README.md`.
