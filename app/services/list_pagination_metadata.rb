# frozen_string_literal: true

class ListPaginationMetadata
  def self.call(pagy)
    new(pagy).send(:call)
  end

  def initialize(pagy)
    @pagy = pagy
  end

  private

  def call
    {
      total_count: pagy.count,
      total_pages: pagy.pages,
      current_page_items: pagy.in
    }
  end

  attr_reader :pagy
end
