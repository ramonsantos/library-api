# frozen_string_literal: true

class Errors::UnprocessableEntityError < StandardError
  attr_reader :entries

  def initialize(entries)
    super()

    @entries = entries
  end
end
