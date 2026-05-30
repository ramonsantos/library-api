# frozen_string_literal: true

class ListPaginationMetadataService < ApplicationService
  def initialize(pagy)
    super()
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
