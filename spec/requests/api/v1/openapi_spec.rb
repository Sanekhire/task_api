require "swagger_helper"

RSpec.describe "Task Tracker API V1", openapi_spec: "v1/openapi.yaml", type: :request do
  path "/api/v1/tasks" do
    get "Lists tasks in a calendar window" do
      tags "Tasks"
      produces "application/json"
      security [{ bearerAuth: [] }]
      parameter name: "Authorization", in: :header, getter: :authorization, type: :string
      parameter name: :from, in: :query, schema: { type: :string, format: :date }
      parameter name: :to, in: :query, schema: { type: :string, format: :date }
      parameter name: "statuses[]", in: :query, getter: :statuses,
                schema: { type: :array, items: { type: :string } }, required: false

      response "200", "tasks found" do
        def user = @user ||= create(:user)
        def task = @task ||= create(:task, :active, user:, scheduled_at: Time.zone.local(2026, 5, 13, 10))

        def task_event
          @task_event ||= create(:task_event, task:, user:, scheduled_at: Time.zone.local(2026, 5, 13, 10))
        end

        def authorization
          task_event
          "Bearer #{JwtToken.encode(user)}"
        end

        def from = "2026-05-13"
        def to = "2026-05-13"
        def statuses = ["active"]

        run_test!
      end
    end

    post "Creates a task" do
      tags "Tasks"
      produces "application/json"
      security [{ bearerAuth: [] }]
      parameter name: "Authorization", in: :header, getter: :authorization, type: :string
      parameter name: "task[title]", in: :query, getter: :task_title, required: true,
                schema: { type: :string, default: "Call patient" }
      parameter name: "task[description]", in: :query, getter: :task_description, required: false,
                schema: { type: :string, default: "Confirm appointment" }
      parameter name: "task[scheduled_at]", in: :query, getter: :task_scheduled_at, required: false,
                schema: { type: :string, format: :"date-time", example: "2026-05-14T10:00:00+03:00" }
      parameter name: "task[status]", in: :query, getter: :task_status, required: false,
                schema: {
                  type: :string,
                  enum: %w[new active completed cancelled archived],
                  default: "new"
                }
      parameter name: "task[tag_ids][]", in: :query, getter: :task_tag_ids, required: false,
                description: "Tag IDs. Seeded protected tags: 1=отчетность, 2=операции, 3=звонок.",
                schema: { type: :array, items: { type: :integer, enum: [1, 2, 3] }, default: [] },
                style: :form,
                explode: true
      parameter name: "task[recurrence_rule][kind]", in: :query, getter: :recurrence_rule_kind, required: false,
                schema: {
                  type: :string,
                  enum: %w[daily monthly_day specific_dates month_day_parity],
                  default: "daily"
                }
      parameter name: "task[recurrence_rule][interval]", in: :query, getter: :recurrence_rule_interval,
                required: false,
                schema: { type: :integer, default: 1, minimum: 1 }
      parameter name: "task[recurrence_rule][day_of_month]", in: :query, getter: :recurrence_rule_day_of_month,
                required: false,
                schema: { type: :integer, minimum: 1, maximum: 31 }
      parameter name: "task[recurrence_rule][parity]", in: :query, getter: :recurrence_rule_parity, required: false,
                schema: { type: :string, enum: %w[even odd] }
      parameter name: "task[recurrence_rule][starts_on]", in: :query, getter: :recurrence_rule_starts_on,
                required: false,
                schema: { type: :string, format: :date }
      parameter name: "task[recurrence_rule][ends_on]", in: :query, getter: :recurrence_rule_ends_on,
                required: false,
                schema: { type: :string, format: :date }
      parameter name: "task[recurrence_rule][dates][]", in: :query, getter: :recurrence_rule_dates,
                required: false,
                schema: { type: :array, items: { type: :string, format: :date }, default: [] },
                style: :form,
                explode: true

      response "201", "task created" do
        def user = @user ||= create(:user)
        def tag = @tag ||= create(:tag, name: "звонок")
        def authorization = "Bearer #{JwtToken.encode(user)}"
        def today = @today ||= Time.zone.today
        def scheduled_at = Time.zone.local(today.year, today.month, today.day, 10, 0, 0)
        def task_title = "Call patient"
        def task_description = "Confirm appointment"
        def task_scheduled_at = scheduled_at.iso8601
        def task_status = "active"
        def task_tag_ids = [tag.id]
        def recurrence_rule_kind = "daily"
        def recurrence_rule_interval = 1
        def recurrence_rule_starts_on = today.to_s
        def recurrence_rule_ends_on = today.to_s

        run_test! do
          task = Task.find(response.parsed_body.dig("data", "id"))
          expect(task.tags).to contain_exactly(tag)
          expect(task.recurrence_rule).to be_kind_daily
        end
      end
    end
  end

  path "/api/v1/tasks/{id}" do
    patch "Updates task fields" do
      tags "Tasks"
      produces "application/json"
      security [{ bearerAuth: [] }]
      description "Task fields can be updated only while the task status is new."
      parameter name: "Authorization", in: :header, getter: :authorization, type: :string
      parameter name: :id, in: :path, type: :string
      parameter name: "task[title]", in: :query, getter: :task_title, required: false,
                schema: { type: :string, default: "Updated task title" }
      parameter name: "task[description]", in: :query, getter: :task_description, required: false,
                schema: { type: :string, default: "Updated task description" }
      parameter name: "task[scheduled_at]", in: :query, getter: :task_scheduled_at, required: false,
                schema: { type: :string, format: :"date-time", example: "2026-05-14T14:00:00+03:00" }
      parameter name: "task[recurrence_rule][kind]", in: :query, getter: :recurrence_rule_kind, required: false,
                schema: { type: :string, enum: %w[daily monthly_day specific_dates month_day_parity] }
      parameter name: "task[recurrence_rule][interval]", in: :query, getter: :recurrence_rule_interval,
                required: false,
                schema: { type: :integer, minimum: 1 }
      parameter name: "task[recurrence_rule][day_of_month]", in: :query, getter: :recurrence_rule_day_of_month,
                required: false,
                schema: { type: :integer, minimum: 1, maximum: 31 }
      parameter name: "task[recurrence_rule][parity]", in: :query, getter: :recurrence_rule_parity, required: false,
                schema: { type: :string, enum: %w[even odd] }
      parameter name: "task[recurrence_rule][starts_on]", in: :query, getter: :recurrence_rule_starts_on,
                required: false,
                schema: { type: :string, format: :date }
      parameter name: "task[recurrence_rule][ends_on]", in: :query, getter: :recurrence_rule_ends_on,
                required: false,
                schema: { type: :string, format: :date }
      parameter name: "task[recurrence_rule][dates][]", in: :query, getter: :recurrence_rule_dates,
                required: false,
                schema: { type: :array, items: { type: :string, format: :date } },
                style: :form,
                explode: true

      response "200", "task updated" do
        def task = @task ||= create(:task, status: "new")
        def user = @user ||= task.user
        def authorization = "Bearer #{JwtToken.encode(user)}"
        def id = @id ||= task.id
        def today = @today ||= Time.zone.today
        def scheduled_at = Time.zone.local(today.year, today.month, today.day, 14, 0, 0)
        def task_title = "Updated task title"
        def task_description = "Updated task description"
        def task_scheduled_at = scheduled_at.iso8601
        def recurrence_rule_kind = "daily"
        def recurrence_rule_interval = 1
        def recurrence_rule_starts_on = today.to_s

        run_test!
      end

      response "400", "task is not editable after new status" do
        def task = @task ||= create(:task, :active)
        def user = @user ||= task.user
        def authorization = "Bearer #{JwtToken.encode(user)}"
        def id = @id ||= task.id
        def task_title = "Updated task title"

        run_test!
      end
    end
  end

  path "/api/v1/tasks/{id}/status" do
    patch "Changes task status" do
      tags "Tasks"
      produces "application/json"
      security [{ bearerAuth: [] }]
      parameter name: "Authorization", in: :header, getter: :authorization, type: :string
      parameter name: :id, in: :path, type: :string
      parameter name: :status, in: :query, required: true,
                schema: {
                  type: :string,
                  enum: %w[new active completed cancelled archived],
                  default: "cancelled"
                }

      response "200", "task status changed" do
        def task = @task ||= create(:task, status: "new")
        def user = @user ||= task.user
        def authorization = "Bearer #{JwtToken.encode(user)}"
        def id = @id ||= task.id
        def status = "cancelled"

        run_test!
      end
    end
  end

  path "/api/v1/tags" do
    get "Lists available tags" do
      tags "Tags"
      produces "application/json"
      security [{ bearerAuth: [] }]
      parameter name: "Authorization", in: :header, getter: :authorization, type: :string

      response "200", "tags found" do
        def user = @user ||= create(:user)

        def protected_tags
          @protected_tags ||= %w[отчетность операции звонок].map { |name| Tag.find_or_create_by!(name:) }
        end

        def authorization
          protected_tags
          "Bearer #{JwtToken.encode(user)}"
        end

        run_test!
      end
    end
  end

  path "/api/v1/task_events" do
    get "Lists task events in a calendar window" do
      tags "TaskEvents"
      produces "application/json"
      security [{ bearerAuth: [] }]
      parameter name: "Authorization", in: :header, getter: :authorization, type: :string
      parameter name: :from, in: :query, schema: { type: :string, format: :date }
      parameter name: :to, in: :query, schema: { type: :string, format: :date }
      parameter name: "statuses[]", in: :query, getter: :statuses, required: false,
                schema: {
                  type: :array,
                  items: {
                    type: :string,
                    enum: %w[planned in_progress done missed cancelled]
                  }
                },
                style: :form,
                explode: true

      response "200", "task events found" do
        def user = @user ||= create(:user)
        def today = @today ||= Time.zone.today
        def scheduled_at = Time.zone.local(today.year, today.month, today.day, 10, 0, 0)
        def task = @task ||= create(:task, :active, user:, scheduled_at:)
        def task_event = @task_event ||= create(:task_event, task:, user:, scheduled_at:)

        def authorization
          task_event
          "Bearer #{JwtToken.encode(user)}"
        end

        def from = today.to_s
        def to = today.to_s
        def statuses = ["planned"]

        run_test!
      end
    end
  end

  path "/api/v1/task_events/{id}" do
    patch "Updates task event fields" do
      tags "TaskEvents"
      produces "application/json"
      security [{ bearerAuth: [] }]
      description "TaskEvent fields can be updated only while the task event status is planned."
      parameter name: "Authorization", in: :header, getter: :authorization, type: :string
      parameter name: :id, in: :path, type: :string
      parameter name: "task_event[title]", in: :query, getter: :task_event_title, required: false,
                schema: { type: :string, default: "Updated event title" }
      parameter name: "task_event[description]", in: :query, getter: :task_event_description, required: false,
                schema: { type: :string, default: "Updated event description" }
      parameter name: "task_event[scheduled_at]", in: :query, getter: :task_event_scheduled_at, required: false,
                schema: { type: :string, format: :"date-time", example: "2026-05-14T14:00:00+03:00" }

      response "200", "task event updated" do
        def today = @today ||= Time.zone.today
        def scheduled_at = Time.zone.local(today.year, today.month, today.day, 10, 0, 0)
        def task_event = @task_event ||= create(:task_event, scheduled_at:, status: "planned")
        def user = @user ||= task_event.user
        def authorization = "Bearer #{JwtToken.encode(user)}"
        def id = @id ||= task_event.id
        def task_event_title = "Updated event title"
        def task_event_description = "Updated event description"
        def task_event_scheduled_at = scheduled_at.change(hour: 14).iso8601

        run_test!
      end

      response "400", "task event is not editable after planned status" do
        def task_event = @task_event ||= create(:task_event, status: "in_progress")
        def user = @user ||= task_event.user
        def authorization = "Bearer #{JwtToken.encode(user)}"
        def id = @id ||= task_event.id
        def task_event_title = "Updated event title"

        run_test!
      end
    end
  end

  path "/api/v1/task_events/{id}/status" do
    patch "Changes task event status" do
      tags "TaskEvents"
      produces "application/json"
      security [{ bearerAuth: [] }]
      parameter name: "Authorization", in: :header, getter: :authorization, type: :string
      parameter name: :id, in: :path, type: :string
      parameter name: :status, in: :query, required: true,
                schema: {
                  type: :string,
                  enum: %w[planned in_progress done missed cancelled],
                  default: "in_progress"
                }

      response "200", "task event status changed" do
        def task_event = @task_event ||= create(:task_event, status: "planned")
        def user = @user ||= task_event.user
        def authorization = "Bearer #{JwtToken.encode(user)}"
        def id = @id ||= task_event.id
        def status = "in_progress"

        run_test!
      end
    end
  end

  path "/api/v1/users" do
    post "Registers a user" do
      tags "Users"
      produces "application/json"
      security []
      parameter name: "user[email]", in: :query, getter: :user_email, required: true,
                schema: { type: :string, format: :email, default: "doctor@example.test" }

      response "201", "user registered" do
        def user_email = "doctor@example.test"

        run_test!
      end
    end
  end

  path "/api/v1/auth/token" do
    post "Generates a JWT for a user" do
      tags "Auth"
      produces "application/json"
      security []
      parameter name: :email, in: :query, required: true,
                schema: { type: :string, format: :email, default: "doctor@example.test" }

      response "200", "token generated" do
        def user = @user ||= create(:user, email: "doctor@example.test")

        def email
          user
          "doctor@example.test"
        end

        run_test!
      end
    end
  end
end
