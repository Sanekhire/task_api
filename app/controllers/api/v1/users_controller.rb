module Api
  module V1
    class UsersController < ApplicationController
      skip_before_action :authenticate_user!
      skip_after_action :verify_pundit_authorization

      def create
        user = User.create!(user_attributes)
        render json: UserSerializer.new(user, meta: { token: JwtToken.encode(user) }).serializable_hash,
               status: :created
      end

      private

      def user_attributes
        params.require(:user).permit(:email)
      end
    end
  end
end
