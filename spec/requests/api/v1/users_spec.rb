require "rails_helper"

RSpec.describe "API V1 Users", type: :request do
  describe "POST /api/v1/users" do
    it "creates a regular user without authorization and returns a JWT" do
      post "/api/v1/users",
           params: { user: { email: "Doctor@example.test", role: "admin" } }

      token = response.parsed_body.dig("meta", "token")
      user = User.find(response.parsed_body.dig("data", "id"))

      expect(response).to have_http_status(:created)
      expect(user.email).to eq("doctor@example.test")
      expect(user).to be_role_user
      expect(JwtToken.decode(token).fetch("sub")).to eq(user.id)
    end
  end

  describe "POST /api/v1/auth/token" do
    it "generates a JWT for an existing user without authorization" do
      user = create(:user, email: "doctor@example.test")

      post "/api/v1/auth/token", params: { email: "Doctor@example.test" }

      token = response.parsed_body.dig("meta", "token")
      expect(response).to have_http_status(:ok)
      expect(JwtToken.decode(token).fetch("sub")).to eq(user.id)
    end
  end
end
