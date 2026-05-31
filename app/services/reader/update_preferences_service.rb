# frozen_string_literal: true

class Reader::UpdatePreferencesService < ApplicationService
  def initialize(reader:, set: {}, unset: [], if_match: nil)
    super()
    @reader = reader
    @set = normalize_set(set)
    @unset = normalize_unset(unset)
    @if_match = if_match
  end

  private

  attr_reader :reader, :set, :unset, :if_match

  def call
    validate_operations_present!
    validate_preference_payload!

    result = execute_atomic_update!
    raise preferences_outdated_error! if result.rows.empty? && expected_updated_at_token.present?

    reader.reload
  end

  def validate_operations_present!
    return if set.present? || unset.present?

    raise Errors::BadRequestError.new(:empty_preference_operations, attribute: :attributes)
  end

  def validate_preference_payload!
    contract = ReaderPreferencesUpdate.new(set: set, unset: unset)
    return if contract.valid?

    raise Errors::UnprocessableEntityError, contract.error_entries
  end

  def execute_atomic_update!
    sql = <<~SQL.squish
      UPDATE readers
      SET preferences = (preferences || ?::hstore)#{unset_sql_fragment},
          updated_at = CURRENT_TIMESTAMP
      WHERE id = ?
        AND (? IS NULL OR to_char(date_trunc('milliseconds', updated_at AT TIME ZONE 'UTC'), 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') = ?)
      RETURNING id
    SQL

    Reader.connection.exec_query(
      Reader.sanitize_sql_array(
        [
          sql,
          serialized_set_hstore,
          reader.id,
          expected_updated_at_token,
          expected_updated_at_token
        ]
      )
    )
  end

  def unset_sql_fragment
    return '' if unset.empty?

    keys_sql = unset.map { |key| Reader.connection.quote(key) }.join(', ')

    " - ARRAY[#{keys_sql}]::text[]"
  end

  def serialized_set_hstore
    hstore_type.serialize(set)
  end

  def hstore_type
    @hstore_type ||= ActiveRecord::ConnectionAdapters::PostgreSQL::OID::Hstore.new
  end

  def expected_updated_at_token
    return @expected_updated_at_token if defined?(@expected_updated_at_token)

    parsed_time = parse_if_match(if_match)
    @expected_updated_at_token = parsed_time&.utc&.iso8601(3)
  end

  def parse_if_match(header_value)
    return nil if header_value.blank?

    token = header_value.to_s.strip.delete_prefix('W/').delete_prefix('"').delete_suffix('"')
    Time.zone.parse(token)
  end

  def preferences_outdated_error!
    raise Errors::ConflictError.new('', nil, reason: :preferences_outdated)
  end

  def normalize_set(raw_set)
    hash =
      case raw_set
      when ActionController::Parameters then raw_set.to_unsafe_h
      else raw_set.to_h
      end

    hash.transform_keys(&:to_s)
  end

  def normalize_unset(raw_unset)
    Array(raw_unset).map(&:to_s)
  end
end
