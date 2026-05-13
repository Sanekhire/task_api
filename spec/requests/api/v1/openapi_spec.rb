require "swagger_helper"

RSpec.describe "Task Tracker API V1", openapi_spec: "v1/openapi.yaml", type: :request do
  path "/api/v1/tasks" do
    get "Lists tasks in a calendar window" do
      tags "Tasks"
      produces "application/json"
      security [{ bearerAuth: [] }]
      parameter name: :Authorization, in: :header, type: :string
      parameter name: :from, in: :query, schema: { type: :string, format: :date }
      parameter name: :to, in: :query, schema: { type: :string, format: :date }
      parameter name: "statuses[]", in: :query, schema: { type: :array, items: { type: :string } }, required: false

      response "200", "tasks found" do
        let(:user) { create(:user) }
        let(:task) { create(:task, :active, user:, scheduled_at: Time.zone.local(2026, 5, 13, 10)) }
        let(:Authorization) { "Bearer #{JwtToken.encode(user)}" }
        let(:from) { "2026-05-13" }
        let(:to) { "2026-05-13" }
        let(:"statuses[]") { ["active"] }

        before do
          create(:task_event, task:, user:, scheduled_at: Time.zone.local(2026, 5, 13, 10))
        end

        run_test!
      end
    end

    post "Creates a task" do
      tags "Tasks"
      consumes "application/json"
      produces "application/json"
      security [{ bearerAuth: [] }]
      parameter name: :Authorization, in: :header, type: :string
      parameter name: :task_payload, in: :body, schema: {
        type: :object,
        properties: {
          task: {
            type: :object,
            properties: {
              title: { type: :string },
              description: { type: :string },
              scheduled_at: { type: :string, format: :"date-time" },
              status: { type: :string }
            },
            required: %w[title scheduled_at]
          }
        },
        required: %w[task]
      }

      response "201", "task created" do
        let(:user) { create(:user) }
        let(:Authorization) { "Bearer #{JwtToken.encode(user)}" }
        let(:task_payload) do
          {
            task: {
              title: "Call patient",
              description: "Confirm appointment",
              scheduled_at: "2026-05-13T10:00:00+03:00",
              status: "active"
            }
          }
        end

        run_test!
      end
    end
  end
end
