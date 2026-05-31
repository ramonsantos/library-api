# frozen_string_literal: true

module Api::ErrorHandler
  extend ActiveSupport::Concern

  included do
    rescue_from ActionController::ParameterMissing,   with: :render_api_error
    rescue_from ActiveRecord::RecordInvalid,          with: :render_api_error
    rescue_from ActiveRecord::RecordNotUnique,        with: :render_api_error
    rescue_from ActiveRecord::DeleteRestrictionError, with: :render_api_error
    rescue_from Errors::ConflictError,                with: :render_api_error
    rescue_from Errors::BadRequestError,              with: :render_api_error
    rescue_from Errors::NotFoundError,                with: :render_api_error
    rescue_from Errors::ForbiddenError,               with: :render_api_error
    rescue_from Errors::UnprocessableEntityError,     with: :render_api_error
    rescue_from Pundit::NotAuthorizedError,           with: :render_forbidden_error
  end

  def render_forbidden_error(_error)
    render_api_error(Errors::ForbiddenError.new)
  end

  private

  def render_api_error(error)
    result = Api::ErrorMapperService.call(error, controller_name: controller_name)

    render(json: result.fetch(:body), status: result.fetch(:http_status))
  end
end
