# frozen_string_literal: true

class Errors::BadRequestError < StandardError
  attr_reader :error_code, :parameter, :detail_value, :attribute

  def initialize(error_code, parameter = nil, detail_value = nil, attribute: nil)
    super()

    @error_code = error_code
    @parameter = parameter
    @detail_value = detail_value
    @attribute = attribute
  end
end
