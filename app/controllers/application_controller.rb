# frozen_string_literal: true

class ApplicationController < ActionController::API
  rescue_from ActionController::ParameterMissing, with: :render_parameter_missing_error
  rescue_from ActiveRecord::RecordInvalid,        with: :render_invalid_error
  rescue_from Errors::ConflictError,              with: :render_record_not_unique_error

  protected

  def render_parameter_missing_error(error)
    render(json: build_errors(:parameter_missing, error), status: :bad_request)
  end

  def render_record_not_unique_error(error)
    render(json: build_errors(:record_not_unique, error), status: :conflict)
  end

  def render_invalid_error(error)
    render(json: build_errors(:record_invalid, error), status: :unprocessable_content)
  end

  private

  def build_errors(method, error, options = {})
    ApiErrorSerializer.new(error, options).serialize(method)
  end
end
