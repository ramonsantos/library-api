# frozen_string_literal: true

module BooksIndexConcern
  extend ActiveSupport::Concern

  private

  def index_scope
    Book.order(index_sort_criteria).by_title_prefix_filter(
      index_permitted_params.dig(:filter, :title)
    ).by_isbn_filter(
      index_permitted_params.dig(:filter, :isbn)
    ).includes(
      :cover_image_attachment
    )
  end

  def index_sort_criteria
    ListSortCriteriaService.call(
      index_permitted_params[:sort],
      allowed_fields: ['title', 'isbn'],
      default_order: { title: :asc }
    )
  end
end
