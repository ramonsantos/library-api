# frozen_string_literal: true

class Errors::UnsupportedMediaTypeError < StandardError
  attr_reader :error_code, :attribute

  def initialize(error_code = :invalid_cover_image_type, attribute = :cover_image)
    super()

    @error_code = error_code
    @attribute = attribute
  end
end
