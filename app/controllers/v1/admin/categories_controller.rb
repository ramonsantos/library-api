# frozen_string_literal: true

class V1::Admin::CategoriesController < ApplicationController
  include IndexConcern

  before_action :authenticate_admin_user!

  # GET /admin/categories
  def index
    order = ListSortCriteria.call(index_permitted_params[:sort], allowed_fields: ['name'], default_order: { name: :asc })
    scope = Category.order(order).by_name_prefix_filter(index_permitted_params.dig(:filter, :name))

    response_body = fetch_data_and_build_index_response_body(scope, Admin::CategorySerializer)

    render(json: response_body, status: :ok)
  end

  # POST /admin/categories
  def create
    category = Category.create!(category_params)

    render(json: Admin::CategorySerializer.new(category), status: :created)
  rescue ActiveRecord::RecordNotUnique => error
    raise Errors::ConflictError.new(error.message, 'category')
  end

  # PATCH /admin/categories/:id
  def update
    category.update!(category_params)

    render(json: Admin::CategorySerializer.new(category))
  rescue ActiveRecord::RecordNotUnique => error
    raise Errors::ConflictError.new(error.message, 'category')
  end

  # DELETE /admin/categories/:id
  def destroy
    category.destroy!

    head(:no_content)
  end

  private

  def index_permitted_params
    params.permit(:sort, filter: [:name], page: [:offset, :limit])
  end

  def category
    @category ||= fetch_category
  end

  def fetch_category
    Category.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    raise Errors::NotFoundError.new('Category not found', 'Category', 'id')
  end

  def category_params
    params.require(:data).require(:attributes).permit(:code, :name)
  end
end
