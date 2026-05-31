# frozen_string_literal: true

class ReaderPreferencesUpdate
  include ActiveModel::Model
  include ActiveModel::Validations

  attr_reader :set, :unset

  def initialize(set:, unset:)
    @set = set
    @unset = unset
  end

  validate :validate_set_entries
  validate :validate_unset_entries

  def error_entries
    errors.map do |error|
      {
        title: I18n.t('api_error.record_invalid.blank.title'),
        detail: I18n.t(
          'api_error.record_invalid.blank.detail',
          entity: self.class.name,
          attribute: error_attribute_name(error.attribute),
          count: nil
        ),
        code: I18n.t('api_error.record_invalid.blank.code'),
        source: { pointer: Api::SourcePointer.for(error.attribute) }
      }
    end
  end

  private

  def validate_set_entries
    set.each do |key, value|
      key_string = key.to_s

      if key_string.blank?
        errors.add(:set__, :blank)
        next
      end

      errors.add(:"set__#{key_string}", :blank) unless value.is_a?(String) && value.present?
    end
  end

  def validate_unset_entries
    unset.each do |key|
      unless key.is_a?(String) && key.present?
        errors.add(:unset, :blank)
        break
      end
    end
  end

  def error_attribute_name(attribute)
    attribute_string = attribute.to_s
    return "set/#{attribute_string.delete_prefix('set__')}" if attribute_string.start_with?('set__')

    attribute_string
  end
end
