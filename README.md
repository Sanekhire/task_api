# Task API

Rails API-only модуль трекера задач для медицинской информационной системы.

Проект реализует задачи-шаблоны (`Task`), материализованные календарные события (`TaskEvent`), правила повторяемости (`RecurrenceRule`), теги (`Tag`) и пользователей-владельцев (`User`). Обычные календарные списки читают `TaskEvent` из PostgreSQL, а будущие события создаются ограниченным rolling window.

## Стек

- Ruby `3.4.7`
- Rails `8.1.x` в API-only режиме
- PostgreSQL `16+`
- JWT Bearer authentication
- Pundit authorization
- jsonapi-serializer
- RSpec + rswag/OpenAPI
- RuboCop + rubocop-rails + rubocop-rspec
- Docker Compose

## Локальный запуск

```bash
docker compose up --build
```

Приложение будет доступно на `http://localhost:3000`.

PostgreSQL из Docker Compose публикуется на порту хоста `5433`, внутри контейнера используется стандартный `5432`.

Подготовка БД внутри контейнера:

```bash
docker compose run --rm web bin/rails db:prepare db:seed
```

При запуске web-контейнера через Rails server entrypoint проверяет pending migrations и выполняет `db:migrate`, если они есть.

Для запуска без Docker нужен PostgreSQL и переменные подключения:

```bash
bundle install
bin/rails db:prepare db:seed
bin/rails server
```

## Переменные окружения

- `POSTGRES_HOST`
- `POSTGRES_USER`
- `POSTGRES_PASSWORD`
- `JWT_SECRET`
- `RAILS_ENV`
- `TZ=Europe/Moscow`

В Docker Compose используются development defaults: пользователь/пароль БД `task_api/task_api`.

## API и Swagger

Swagger UI:

```text
http://localhost:3000/api-docs
```

Генерация OpenAPI:

```bash
RAILS_ENV=test bundle exec rails rswag:specs:swaggerize
```

OpenAPI файл сохраняется в `openapi/v1/openapi.yaml`.

Основные endpoints:

- `POST /api/v1/users`
- `POST /api/v1/auth/token`
- `GET /api/v1/tasks?from=YYYY-MM-DD&to=YYYY-MM-DD&statuses[]=active`
- `GET /api/v1/tasks/:id`
- `POST /api/v1/tasks`
- `PATCH /api/v1/tasks/:id`
- `PATCH /api/v1/tasks/:id/status`
- `DELETE /api/v1/tasks/:id`
- `GET /api/v1/tags`
- `GET /api/v1/task_events?from=YYYY-MM-DD&to=YYYY-MM-DD&statuses[]=planned`
- `GET /api/v1/task_events/:id`
- `PATCH /api/v1/task_events/:id`
- `PATCH /api/v1/task_events/:id/status`
- `POST /api/v1/tasks/:task_id/tags/:tag_id`
- `DELETE /api/v1/tasks/:task_id/tags/:tag_id`

## Авторизация

API ожидает JWT Bearer token:

```http
Authorization: Bearer <token>
```

Payload должен содержать `sub` с id пользователя. В коде генерация и проверка токена находятся в `JwtToken`; секрет берется из `JWT_SECRET`, а при его отсутствии из Rails `secret_key_base`.

Для тестового сценария доступны публичные endpoints:

- `POST /api/v1/users` регистрирует пользователя по `email` и возвращает JWT;
- `POST /api/v1/auth/token` выдает JWT по `email` существующего пользователя.

Публичная регистрация принимает только `email`; передать `role` через нее нельзя. Это демонстрационный вариант авторизации для понимания работы API. Для промышленного проекта рекомендуется заменить его на Devise или аналогичный механизм с подтверждением почты и паролями.

Pundit `policy_scope` ограничивает списки текущим пользователем.

## Доменная логика

`Task` хранит базовое описание и статус:

- `new`
- `active`
- `completed`
- `cancelled`
- `archived`

`TaskEvent` хранит рабочую и историческую копию данных задачи:

- `planned`
- `in_progress`
- `done`
- `missed`
- `cancelled`

`TaskEvent.scheduled_at` можно переносить только внутри той же календарной даты `Europe/Moscow`. Уникальность события защищена индексом `task_id + date(scheduled_at)` в московской календарной зоне.

Поля `Task` можно редактировать только пока задача находится в статусе `new`. Смена статуса выполняется отдельным endpoint `PATCH /api/v1/tasks/:id/status`.

Поля `TaskEvent` можно редактировать только пока событие находится в статусе `planned`. Смена статуса выполняется отдельным endpoint `PATCH /api/v1/task_events/:id/status`.

Повторяемость поддерживает:

- `daily`
- `monthly_day`
- `specific_dates`
- `month_day_parity`

Изменение `RecurrenceRule` влияет только на будущую генерацию и не меняет уже созданные `TaskEvent`.

Для повторяемых задач `RecurrenceRule.starts_on` задает начало генерации. Если `starts_on` не указан, старт берется от даты создания `Task`. `Task.scheduled_at` является верхним пределом генерации событий и не должен превышаться.

## Rolling materialization и missed events

События не создаются бесконечно вперед. `TaskEvents::MaterializeWindow` генерирует `planned` события в ограниченном окне:

- default window: `31` день;
- hard max: `92` дня.

При первичной генерации после создания активной задачи или перевода задачи в `active` окно дополнительно ограничивается датой `Task.scheduled_at`. Если эта дата уже раньше текущей даты, первичная генерация пропускается.

`TaskEvents::MaterializeMissed` материализует прошедшее окно и переводит просроченные незавершенные события в `missed`.

Повторный запуск безопасен за счет уникального индекса и поиска существующего события по дате.

## Удаление и архивация

Обычный API не удаляет исторические данные:

- `Task` без `TaskEvent` может быть физически удалена владельцем;
- `Task` с `TaskEvent` переводится в `archived`;
- `TaskEvent` не удаляется через обычный API, только переводится в `cancelled`;
- protected `Tag` нельзя изменять и удалять.

Seed создает protected tags:

- `отчетность`
- `операции`
- `звонок`

## Административная часть

`supervisor/admin` роли заложены в `User.role`, но полноценный admin namespace пока не реализован.

Будущая Rails admin часть может включать:

- просмотр всех `Task`, `TaskEvent`, `Tag`, `User`;
- принудительную архивацию и восстановление;
- просмотр связей `Task -> TaskEvent`;
- управление protected tags только через административные правила;
- audit/history просмотра и изменений.

## Возможный audit/history

Отдельная history table сейчас не реализована.

При появлении бизнес-требования можно добавить `task_event_changes` или `history_changes` с полями:

- `entity_type`
- `entity_id`
- `field_name`
- `old_value`
- `new_value`
- `changed_by_id`
- `changed_at`

## Проверки

```bash
bundle exec rubocop
RAILS_ENV=test bundle exec rspec
RAILS_ENV=test bundle exec rails rswag:specs:swaggerize
```

CI выполняет подготовку БД, RuboCop, RSpec и генерацию OpenAPI.
