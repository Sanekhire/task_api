require "rails_helper"

RSpec.describe "API V1 Tags", type: :request do
  describe "GET /api/v1/tags" do
    it "returns available tags including protected tags" do
      user = create(:user)
      protected_tag = Tag.find_or_create_by!(name: "звонок")
      custom_tag = create(:tag, name: "custom")

      get "/api/v1/tags", headers: auth_headers(user)

      expect(response).to have_http_status(:ok)
      ids = response.parsed_body.fetch("data").pluck("id")
      expect(ids).to include(protected_tag.id.to_s, custom_tag.id.to_s)
    end
  end
end
