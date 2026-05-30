# frozen_string_literal: true

class ApplicationController < ActionController::API
  rescue_from ActionController::ParameterMissing,   with: :render_parameter_missing_error
  rescue_from ActiveRecord::RecordInvalid,          with: :render_invalid_error
  rescue_from Errors::ConflictError,                with: :render_record_not_unique_error
  rescue_from ActiveRecord::DeleteRestrictionError, with: :render_delete_restriction_error
  rescue_from Errors::BadRequestError,              with: :render_bad_request_error
  rescue_from Errors::NotFoundError,                with: :render_not_found_error
  rescue_from Errors::UnsupportedMediaTypeError,    with: :render_unsupported_media_type_error
  rescue_from Errors::PayloadTooLargeError,         with: :render_payload_too_large_error

  protected

  def render_parameter_missing_error(error)
    render(json: build_errors(:parameter_missing, error), status: :bad_request)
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

  def render_bad_request_error(error)
    render(json: build_errors(:bad_request, error), status: :bad_request)
  end

  def render_unsupported_media_type_error(error)
    render(json: build_errors(:unsupported_media_type, error), status: :unsupported_media_type)
  end

  def render_payload_too_large_error(error)
    render(json: build_errors(:payload_too_large, error), status: :content_too_large)
  end

  private

  def uniqueness_conflict?(error)
    error.record.errors.any? { |e| e.type == :taken }
  end

  def build_errors(method, error, options = {})
    ApiErrorSerializer.new(error, options).serialize(method)
  end
end
