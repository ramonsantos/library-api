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
    if cover_image_type_error?(error)
      render(json: build_cover_image_type_errors(error), status: :unsupported_media_type)
    elsif cover_image_size_error?(error)
      render(json: build_cover_image_size_errors(error), status: :content_too_large)
    elsif uniqueness_conflict?(error)
      render(json: build_errors(:record_invalid_duplicates_only, error), status: :conflict)
    else
      render(json: build_errors(:record_invalid, error), status: :unprocessable_content)
    end
  end

  def render_delete_restriction_error(error)
    render(
      json: build_errors(
        :delete_restriction,
        error,
        resource_label: controller_name.classify,
        dependent_label: delete_restriction_dependent_label
      ),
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

  def cover_image_type_error?(error)
    error.record.errors.any? { |e| e.type == :invalid_cover_image_type }
  end

  def cover_image_size_error?(error)
    error.record.errors.any? { |e| e.type == :invalid_cover_image_size }
  end

  def build_cover_image_type_errors(error)
    { errors: cover_image_error_entries(error, 'unsupported_media_type', :invalid_cover_image_type) }
  end

  def build_cover_image_size_errors(error)
    { errors: cover_image_error_entries(error, 'payload_too_large', :invalid_cover_image_size) }
  end

  def cover_image_error_entries(error, namespace, error_type)
    error.record.errors.filter_map do |record_error|
      next unless record_error.type == error_type

      {
        title: I18n.t("api_error.#{namespace}.#{error_type}.title"),
        detail: I18n.t("api_error.#{namespace}.#{error_type}.detail"),
        code: I18n.t("api_error.#{namespace}.#{error_type}.code"),
        source: { pointer: "/data/attributes/#{record_error.attribute}" }
      }
    end
  end

  def delete_restriction_dependent_label
    case controller_name
    when 'books' then 'book copies'
    else 'books'
    end
  end

  def build_errors(method, error, options = {})
    ApiErrorSerializer.new(error, options).serialize(method)
  end
end
