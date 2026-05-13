require "rails_helper"

RSpec.describe "API V1 Tasks", type: :request do
  describe "GET /api/v1/tasks" do
    it "requires JWT authentication" do
      get "/api/v1/tasks"

      expect(response).to have_http_status(:unauthorized)
    end

    it "returns only current user tasks in a calendar window" do
      user = create(:user)
      other_user = create(:user)
      own_task = create(:task, :active, user:, scheduled_at: Time.zone.local(2026, 5, 13, 10))
      other_task = create(:task, :active, user: other_user, scheduled_at: Time.zone.local(2026, 5, 13, 10))
      create(:task_event, task: own_task, user:, scheduled_at: Time.zone.local(2026, 5, 13, 10))
      create(:task_event, task: other_task, user: other_user, scheduled_at: Time.zone.local(2026, 5, 13, 10))

      get "/api/v1/tasks",
          params: { from: "2026-05-13", to: "2026-05-13" },
          headers: auth_headers(user)

      body = response.parsed_body
      expect(response).to have_http_status(:ok)
      expect(body.fetch("data").pluck("id")).to eq([own_task.id.to_s])
    end
  end

  describe "POST /api/v1/tasks" do
    it "creates an active one-time task and its event" do
      user = create(:user)

      post "/api/v1/tasks",
           params: {
             task: {
               title: "Call patient",
               description: "Confirm appointment",
               scheduled_at: "2026-05-13T10:00:00+03:00",
               status: "active"
             }
           },
           headers: auth_headers(user)

      task = Task.find(response.parsed_body.dig("data", "id"))
      expect(response).to have_http_status(:created)
      expect(task.task_events.count).to eq(1)
    end
  end

  describe "PATCH /api/v1/tasks/:id/status" do
    it "changes status separately from generic update" do
      task = create(:task, status: "new")

      patch "/api/v1/tasks/#{task.id}/status",
            params: { status: "cancelled" },
            headers: auth_headers(task.user)

      expect(response).to have_http_status(:ok)
      expect(task.reload).to be_status_cancelled
    end
  end
end
