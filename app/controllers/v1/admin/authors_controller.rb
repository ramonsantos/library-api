# frozen_string_literal: true

class V1::Admin::AuthorsController < ApplicationController
  include IndexConcern

  before_action :authenticate_admin_user!

  # GET /admin/authors
  def index
    order = ListSortCriteria.call(index_permitted_params[:sort], allowed_fields: ['name'], default_order: { name: :asc })
    scope = Author.order(order).by_name_prefix_filter(index_permitted_params.dig(:filter, :name))

    response_body = fetch_data_and_build_index_response_body(scope, Admin::AuthorSerializer)

    render(json: response_body, status: :ok)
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

  def index_permitted_params
    params.permit(:sort, filter: [:name], page: [:offset, :limit])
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
