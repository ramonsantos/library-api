# frozen_string_literal: true

class Errors::ConflictError < StandardError
  attr_accessor :model_name, :reason

  def initialize(message = nil, model_name = nil, reason: nil)
    super(message.to_s)

    @model_name = model_name
    @reason = reason
  end
end
