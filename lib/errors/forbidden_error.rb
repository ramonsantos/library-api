# frozen_string_literal: true

class Errors::ForbiddenError < StandardError
  attr_reader :reason

  def initialize(reason: :insufficient_permissions)
    @reason = reason
    super()
  end
end
