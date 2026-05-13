class ApplicationController < ActionController::API
  include Pundit::Authorization

  before_action :authenticate_user!
  after_action :verify_pundit_authorization

  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity
  rescue_from ArgumentError, with: :render_bad_request
  rescue_from Pundit::NotAuthorizedError, with: :render_forbidden

  attr_reader :current_user

  private

  def authenticate_user!
    token = request.authorization&.match(/\ABearer (.+)\z/)&.[](1)
    payload = JwtToken.decode(token)
    @current_user = Current.user = User.find(payload.fetch("sub"))
  rescue JWT::DecodeError, KeyError, ActiveRecord::RecordNotFound
    render json: { errors: [{ detail: "Unauthorized" }] }, status: :unauthorized
  end

  def verify_pundit_authorization
    return if performed?

    if action_name == "index"
      verify_policy_scoped
    else
      verify_authorized
    end
  end

  def render_not_found(error)
    render json: { errors: [{ detail: error.message }] }, status: :not_found
  end

  def render_unprocessable_entity(error)
    render_model_errors(error.record)
  end

  def render_forbidden
    render json: { errors: [{ detail: "Forbidden" }] }, status: :forbidden
  end

  def render_bad_request(error)
    render json: { errors: [{ detail: error.message }] }, status: :bad_request
  end

  def render_model_errors(record)
    render json: {
      errors: record.errors.map { |error| { source: { pointer: error.attribute }, detail: error.full_message } }
    }, status: :unprocessable_content
  end
end
