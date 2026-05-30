# frozen_string_literal: true

class V1::Admin::AuthorsController < ApplicationController
  include Admin::PaginatedJsonApiListing
  include Admin::FetchResource

  before_action :authenticate_admin_user!

  # GET /admin/authors
  def index
    scope = name_filtered_scope(Author)
    pagination, records = pagy(:offset, scope, **pagy_list_options)

    return unless stale?(etag: collection_index_etag(scope, pagination, records))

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

  def author
    @author ||= fetch_author
  end

  def fetch_author
    fetch_record(Author, params[:id], message: 'Author not found', model_name: 'Author')
  end

  def author_params
    params.require(:data).require(:attributes).permit(:name, :nationality, :biography)
  end
end
