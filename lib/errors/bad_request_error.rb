# frozen_string_literal: true

class Errors::BadRequestError < StandardError
  attr_reader :error_code, :parameter, :detail_value

  def initialize(error_code, parameter = nil, detail_value = nil)
    super()

    @error_code = error_code
    @parameter = parameter
    @detail_value = detail_value
  end
end
