# frozen_string_literal: true

class ApiErrorSerializer
  attr_reader :error, :options

  def initialize(error, options = {})
    @error   = error
    @options = options
  end

  def serialize(method)
    { errors: send(method) }
  end

  private

  def parameter_missing
    [
      {
        title: 'Attribute is required',
        detail: "The attribute '#{error.param}' can't be blank",
        code: :attribute_blank,
        source: { pointer: build_source_pointer(error.param) }
      }
    ]
  end

  def record_not_unique
    [
      {
        title: 'Resource already exists',
        detail: "This #{error.model_name.capitalize} already exists",
        code: :resource_already_exists,
        source: {}
      }
    ]
  end

  def record_not_found
    [
      {
        title: 'Resource not found',
        detail: "The #{error&.model_name} with the given #{error.identifier} was not found",
        code: :resource_not_found,
        source: {}
      }
    ]
  end

  def record_invalid
    record.errors.errors.map! do |error|
      {
        title:  I18n.t("api_error.record_invalid.#{error.type}.title"),
        detail: build_detail(record.class, error),
        code:   I18n.t("api_error.record_invalid.#{error.type}.code"),
        source: { pointer: build_source_pointer(error.attribute) }
      }
    end
  end

  def record_invalid_duplicates_only
    [
      {
        title: 'Resource already exists',
        detail: "This #{record.class} already exists",
        code: :resource_already_exists,
        source: {}
      }
    ]
  end

  def delete_restriction
    [
      {
        title: 'Deletion not allowed',
        detail: "This #{options[:resource_label]} cannot be deleted while it has one or more #{options[:dependent_label]}.",
        code: :resource_has_dependent_records,
        source: {}
      }
    ]
  end

  def bad_request
    build_api_error('bad_request', source: { parameter: error.parameter.to_s })
  end

  def unsupported_media_type
    build_api_error('unsupported_media_type')
  end

  def payload_too_large
    build_api_error('payload_too_large')
  end

  def build_detail(record, error, type = nil)
    I18n.t(
      "api_error.record_invalid.#{type || error.type}.detail",
      entity: record,
      attribute: error.attribute,
      count: error.try(:options).try(:fetch, :count, nil)
    )
  end

  def record
    @record ||= error.record
  end

  def build_source_pointer(attribute)
    return '/data'                 if attribute == :data
    return '/data/attributes'      if attribute == :attributes
    return '/data/relationships'   if attribute == :relationships

    "/data/attributes/#{attribute}"
  end

  def build_api_error(namespace, source: nil)
    detail_key = "api_error.#{namespace}.#{error.error_code}.detail"
    detail = error.try(:detail_value).present? ? I18n.t(detail_key, field: error.detail_value) : I18n.t(detail_key)

    [
      {
        title: I18n.t("api_error.#{namespace}.#{error.error_code}.title"),
        detail: detail,
        code: I18n.t("api_error.#{namespace}.#{error.error_code}.code"),
        source: source || { pointer: build_source_pointer(error.attribute) }
      }
    ]
  end
end
