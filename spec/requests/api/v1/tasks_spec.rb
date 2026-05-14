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
      today = Time.zone.today
      scheduled_at = Time.zone.local(today.year, today.month, today.day, 10, 0, 0)
      own_task = create(:task, :active, user:, scheduled_at:)
      other_task = create(:task, :active, user: other_user, scheduled_at:)
      create(:task_event, task: own_task, user:, scheduled_at:)
      create(:task_event, task: other_task, user: other_user, scheduled_at:)

      get "/api/v1/tasks",
          params: { from: today.to_s, to: today.to_s },
          headers: auth_headers(user)

      body = response.parsed_body
      expect(response).to have_http_status(:ok)
      expect(body.fetch("data").pluck("id")).to eq([own_task.id.to_s])
    end

    it "returns tasks scheduled in the window even before event materialization" do
      user = create(:user)
      today = Time.zone.today
      scheduled_at = Time.zone.local(today.year, today.month, today.day, 10, 0, 0)
      task = create(:task, user:, scheduled_at:)

      get "/api/v1/tasks",
          params: { from: today.to_s, to: today.to_s },
          headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.fetch("data").pluck("id")).to eq([task.id.to_s])
    end
  end

  describe "POST /api/v1/tasks" do
    it "creates an active one-time task and its event" do
      user = create(:user)
      today = Time.zone.today
      scheduled_at = Time.zone.local(today.year, today.month, today.day, 10, 0, 0)
      post_task(user, scheduled_at)

      task = Task.find(response.parsed_body.dig("data", "id"))
      expect(response).to have_http_status(:created)
      expect(task.task_events.count).to eq(1)
    end

    def post_task(user, scheduled_at)
      post "/api/v1/tasks",
           params: {
             task: {
               title: "Call patient",
               description: "Confirm appointment",
               scheduled_at: scheduled_at.iso8601,
               status: "active"
             }
           },
           headers: auth_headers(user)
    end
  end

  describe "PATCH /api/v1/tasks/:id" do
    it "updates task fields while it is new" do
      task = create(:task, status: "new")

      patch "/api/v1/tasks/#{task.id}",
            params: { task: { title: "Updated task title" } },
            headers: auth_headers(task.user)

      expect(response).to have_http_status(:ok)
      expect(task.reload.title).to eq("Updated task title")
    end

    it "rejects task field updates after the task leaves new status" do
      task = create(:task, :active)

      patch "/api/v1/tasks/#{task.id}",
            params: { task: { title: "Updated task title" } },
            headers: auth_headers(task.user)

      expect(response).to have_http_status(:bad_request)
      expect(task.reload.title).not_to eq("Updated task title")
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
