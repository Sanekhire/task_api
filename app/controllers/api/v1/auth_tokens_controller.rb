module Api
  module V1
    class AuthTokensController < ApplicationController
      skip_before_action :authenticate_user!
      skip_after_action :verify_pundit_authorization

      def create
        user = User.find_by(email: email_param.strip.downcase)

        if user
          render json: UserSerializer.new(user, meta: { token: JwtToken.encode(user) }).serializable_hash
        else
          render json: { errors: [{ detail: "Unauthorized" }] }, status: :unauthorized
        end
      end

      private

      def email_param
        params.require(:email)
      end
    end
  end
end
