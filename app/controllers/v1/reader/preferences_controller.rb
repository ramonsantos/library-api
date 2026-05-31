# frozen_string_literal: true

class V1::Reader::PreferencesController < V1::Reader::BaseController
  # PATCH /reader/preferences
  def update
    attributes = preference_attributes
    set = attributes[:set]&.to_unsafe_h || {}
    unset = Array(attributes[:unset])

    validate_preference_operations_present!(set, unset)

    reader = Reader::UpdatePreferencesService.call(
      reader: current_reader,
      set: set,
      unset: unset,
      if_match: request.headers['If-Match']
    )

    set_preferences_etag!(reader)

    render(json: Reader::PreferencesSerializer.new(reader), status: :ok)
  end

  private

  def current_reader
    @current_reader ||= current_reader_user.reader
  end

  def preference_attributes
    data = params.require(:data)
    attributes = data[:attributes]
    raise ActionController::ParameterMissing, :attributes if attributes.nil?

    attributes.permit(set: {}, unset: [])
  end

  def validate_preference_operations_present!(set, unset)
    return if set.present? || unset.present?

    raise Errors::BadRequestError.new(:empty_preference_operations, attribute: :attributes)
  end

  def set_preferences_etag!(reader)
    response.headers['ETag'] = %("#{reader.updated_at.utc.iso8601(3)}")
  end
end
