# frozen_string_literal: true

class Api::ErrorMapperService < ApplicationService
  CONFLICT_MODEL_NAMES = {
    'books' => 'book',
    'categories' => 'category',
    'book_copies' => 'book_copy',
    'readers' => 'reader'
  }.freeze

  def initialize(error, context = {})
    super()
    @error = error
    @context = context
  end

  private

  def call
    normalized_error = normalize_error(error)

    {
      http_status: http_status_for(normalized_error),
      body: serializer_for(normalized_error).to_h
    }
  end

  attr_reader :error, :context

  def normalize_error(exception)
    case exception
    when ActiveRecord::RecordNotUnique
      Errors::ConflictError.new(exception.message, conflict_model_name)
    else
      exception
    end
  end

  def http_status_for(exception)
    case exception
    when ActionController::ParameterMissing, Errors::BadRequestError
      :bad_request
    when Errors::NotFoundError
      :not_found
    when Errors::ConflictError
      :conflict
    when Errors::ForbiddenError
      :forbidden
    when ActiveRecord::RecordInvalid
      record_invalid_http_status(exception)
    when Errors::UnprocessableEntityError, ActiveRecord::DeleteRestrictionError
      :unprocessable_content
    else
      raise ArgumentError, "Unhandled error: #{exception.class}"
    end
  end

  def record_invalid_http_status(exception)
    return :unsupported_media_type if cover_image_type_error?(exception)
    return :content_too_large if cover_image_size_error?(exception)
    return :conflict if uniqueness_conflict?(exception)

    :unprocessable_content
  end

  def serializer_for(exception)
    case exception
    when ActiveRecord::RecordInvalid
      record_invalid_serializer(exception)
    when Errors::ConflictError
      ApiErrorSerializer.new(exception, **conflict_serializer_options(exception))
    when Errors::UnprocessableEntityError
      ApiErrorSerializer.new(exception, variant: :unprocessable_entity_entries)
    when ActiveRecord::DeleteRestrictionError
      ApiErrorSerializer.new(exception, **delete_restriction_options)
    else
      ApiErrorSerializer.new(exception)
    end
  end

  def record_invalid_serializer(exception)
    if cover_image_type_error?(exception)
      return ApiErrorSerializer.new(
        exception,
        variant: :cover_image_validation_entries,
        namespace: 'unsupported_media_type',
        error_type: :invalid_cover_image_type
      )
    end

    if cover_image_size_error?(exception)
      return ApiErrorSerializer.new(
        exception,
        variant: :cover_image_validation_entries,
        namespace: 'payload_too_large',
        error_type: :invalid_cover_image_size
      )
    end

    variant = uniqueness_conflict?(exception) ? :record_invalid_duplicates_only_entries : :record_invalid_entries

    ApiErrorSerializer.new(exception, variant: variant)
  end

  def uniqueness_conflict?(exception)
    exception.record.errors.any? { |record_error| record_error.type == :taken }
  end

  def cover_image_type_error?(exception)
    exception.record.errors.any? { |record_error| record_error.type == :invalid_cover_image_type }
  end

  def cover_image_size_error?(exception)
    exception.record.errors.any? { |record_error| record_error.type == :invalid_cover_image_size }
  end

  def conflict_serializer_options(exception)
    return { variant: :preferences_outdated_entries } if exception.reason == :preferences_outdated

    {}
  end

  def delete_restriction_options
    controller_name = context.fetch(:controller_name)

    {
      resource_label: controller_name.classify,
      dependent_label: delete_restriction_dependent_label(controller_name)
    }
  end

  def delete_restriction_dependent_label(controller_name)
    case controller_name
    when 'books' then 'book copies'
    else 'books'
    end
  end

  def conflict_model_name
    CONFLICT_MODEL_NAMES.fetch(context.fetch(:controller_name)) do
      context.fetch(:controller_name).singularize
    end
  end
end
