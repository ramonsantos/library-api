# frozen_string_literal: true

class ApplicationController < ActionController::API
  rescue_from ActionController::ParameterMissing,   with: :render_parameter_missing_error
  rescue_from ActiveRecord::RecordInvalid,          with: :render_invalid_error
  rescue_from Errors::ConflictError,                with: :render_record_not_unique_error
  rescue_from ActiveRecord::DeleteRestrictionError, with: :render_delete_restriction_error
  rescue_from Errors::UnauthorizedError,            with: :render_unauthorized_error
  rescue_from Errors::NotFoundError,                with: :render_not_found_error

  protected

  def render_parameter_missing_error(error)
    render(json: build_errors(:parameter_missing, error), status: :bad_request)
  end

  def render_unauthorized_error(error)
    render(json: build_errors(:unauthorized, error), status: :unauthorized)
  end

  def render_not_found_error(error)
    render(json: build_errors(:record_not_found, error), status: :not_found)
  end

  def render_record_not_unique_error(error)
    render(json: build_errors(:record_not_unique, error), status: :conflict)
  end

  def render_invalid_error(error)
    if uniqueness_conflict?(error)
      render(json: build_errors(:record_invalid_duplicates_only, error), status: :conflict)
    else
      render(json: build_errors(:record_invalid, error), status: :unprocessable_content)
    end
  end

  def render_delete_restriction_error(error)
    render(
      json: build_errors(:delete_restriction, error, resource_label: controller_name.classify),
      status: :unprocessable_content
    )
  end

  private

  def uniqueness_conflict?(error)
    error.record.errors.any? { |e| e.type == :taken }
  end

  def build_errors(method, error, options = {})
    ApiErrorSerializer.new(error, options).serialize(method)
  end
end
