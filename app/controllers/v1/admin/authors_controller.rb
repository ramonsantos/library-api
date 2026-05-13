# frozen_string_literal: true

class V1::Admin::AuthorsController < ApplicationController
  include Admin::PaginatedJsonApiListing

  before_action :authenticate_admin_user!

  # GET /admin/authors
  def index
    scope = authors_for_index
    pagination, records = pagy(:offset, scope, **pagy_list_options)

    return unless stale?(etag: authors_index_etag(scope, pagination, records))

    render_paginated_list(Admin::AuthorSerializer, pagination: pagination, records: records)
  end

  # POST /admin/authors
  def create
    author = Author.create!(author_params)

    render(json: Admin::AuthorSerializer.new(author), status: :created)
  end

  # PATCH /admin/authors/:id
  def update
    author.update!(author_params)

    render(json: Admin::AuthorSerializer.new(author))
  end

  # DELETE /admin/authors/:id
  def destroy
    author.destroy!

    head(:no_content)
  end

  private

  def authors_for_index
    Author
      .by_name_prefix_filter(sanitize_like_prefix_pattern(permitted_filter_name_raw))
      .order(name: name_sort_direction)
  end

  def authors_index_etag(scope, pagination, records)
    [scope, pagination.page, pagination.limit, records.map(&:cache_key_with_version)]
  end

  def author
    @author ||= fetch_author
  end

  def fetch_author
    Author.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    raise Errors::NotFoundError.new('Author not found', 'Author', 'id')
  end

  def author_params
    params.require(:data).require(:attributes).permit(:name, :nationality, :biography)
  end
end
