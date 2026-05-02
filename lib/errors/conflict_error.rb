# frozen_string_literal: true

class Errors::ConflictError < StandardError
  attr_accessor :model_name

  def initialize(message, model_name)
    super(message)

    @model_name = model_name
  end
end
