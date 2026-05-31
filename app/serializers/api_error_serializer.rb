# frozen_string_literal: true

class ApiErrorSerializer
  SCOPE_PARAMETER_MISSING = 'api_error.parameter_missing'
  SCOPE_NOT_FOUND = 'api_error.not_found.resource_not_found'
  SCOPE_CONFLICT = 'api_error.conflict.resource_already_exists'
  SCOPE_DELETE_RESTRICTION = 'api_error.delete_restriction.resource_has_dependent_records'

  STANDARD_ERROR_HANDLERS = {
    ActionController::ParameterMissing => :parameter_missing_entries,
    Errors::NotFoundError => :not_found_entries,
    Errors::ConflictError => :standard_conflict_entries,
    Errors::BadRequestError => :bad_request_entries,
    Errors::ForbiddenError => :forbidden_entries,
    ActiveRecord::DeleteRestrictionError => :delete_restriction_entries
  }.freeze

  attr_reader :error, :options

  def initialize(error, **options)
    @error = error
    @options = options
  end

  def to_h
    { errors: entries }
  end

  def entries
    return send(options[:variant]) if options[:variant]

    handler = STANDARD_ERROR_HANDLERS[error.class]
    return send(handler) if handler

    raise ArgumentError, "Unhandled error: #{error.class}"
  end

  private

  def forbidden_entries
    scope = "api_error.forbidden.#{error.reason}"

    [Api::I18nErrorEntry.build(scope, source: {})]
  end

  def parameter_missing_entries
    [
      Api::I18nErrorEntry.build(
        SCOPE_PARAMETER_MISSING,
        { attribute: error.param.to_s },
        source: { pointer: Api::SourcePointer.for(error.param) }
      )
    ]
  end

  def not_found_entries
    [
      Api::I18nErrorEntry.build(
        SCOPE_NOT_FOUND,
        { model_name: error.model_name, identifier: error.identifier },
        source: {}
      )
    ]
  end

  def standard_conflict_entries
    conflict_entries(model_name: error.model_name.capitalize)
  end

  def conflict_entries(model_name:)
    [
      Api::I18nErrorEntry.build(
        SCOPE_CONFLICT,
        { model_name: model_name },
        source: {}
      )
    ]
  end

  def preferences_outdated_entries
    [Api::I18nErrorEntry.build('api_error.conflict.preferences_outdated', source: {})]
  end

  def unprocessable_entity_entries
    error.entries
  end

  def record_invalid_entries
    record.errors.map do |record_error|
      {
        title: I18n.t("api_error.record_invalid.#{record_error.type}.title"),
        detail: build_record_invalid_detail(record_error),
        code: I18n.t("api_error.record_invalid.#{record_error.type}.code"),
        source: { pointer: Api::SourcePointer.for(record_error.attribute) }
      }
    end
  end

  def record_invalid_duplicates_only_entries
    conflict_entries(model_name: record.class.name)
  end

  def cover_image_validation_entries
    namespace = options.fetch(:namespace)
    error_type = options.fetch(:error_type)

    error.record.errors.filter_map do |record_error|
      next unless record_error.type == error_type

      scope = "api_error.#{namespace}.#{error_type}"

      {
        title: I18n.t("#{scope}.title"),
        detail: I18n.t("#{scope}.detail"),
        code: I18n.t("#{scope}.code"),
        source: { pointer: Api::SourcePointer.for(record_error.attribute) }
      }
    end
  end

  def delete_restriction_entries
    [
      Api::I18nErrorEntry.build(
        SCOPE_DELETE_RESTRICTION,
        {
          resource_label: options.fetch(:resource_label),
          dependent_label: options.fetch(:dependent_label)
        },
        source: {}
      )
    ]
  end

  def bad_request_entries
    namespace = 'bad_request'
    scope = "api_error.#{namespace}.#{error.error_code}"
    detail = bad_request_entries_detail(scope)
    source = bad_request_entries_source

    [
      {
        title: I18n.t("#{scope}.title"),
        detail: detail,
        code: I18n.t("#{scope}.code"),
        source: source
      }
    ]
  end

  def bad_request_entries_detail(scope)
    return I18n.t("#{scope}.detail") if error.try(:detail_value).blank?

    I18n.t("#{scope}.detail", field: error.detail_value)
  end

  def bad_request_entries_source
    return { parameter: error.parameter.to_s } if error.parameter.present?
    return { pointer: Api::SourcePointer.for(error.attribute) } if error.attribute.present?

    { pointer: Api::SourcePointer.for(error.error_code) }
  end

  def build_record_invalid_detail(record_error)
    I18n.t(
      "api_error.record_invalid.#{record_error.type}.detail",
      entity: record.class,
      attribute: record_invalid_attribute_name(record_error),
      count: record_error.try(:options).try(:fetch, :count, nil)
    )
  end

  def record_invalid_attribute_name(record_error)
    attribute_string = record_error.attribute.to_s
    return "set/#{attribute_string.delete_prefix('set__')}" if attribute_string.start_with?('set__')

    attribute_string
  end

  def record
    @record ||= error.record
  end
end
