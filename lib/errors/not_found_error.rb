# frozen_string_literal: true

class Errors::NotFoundError < StandardError
  attr_accessor :model_name, :identifier

  def initialize(message, model_name, identifier = 'id')
    super(message)

    @model_name = model_name
    @identifier = identifier
  end
end
