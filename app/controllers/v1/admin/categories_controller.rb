# frozen_string_literal: true

class V1::Admin::CategoriesController < ApplicationController
  include Admin::PaginatedJsonApiListing

  before_action :authenticate_admin_user!

  # GET /admin/categories
  def index
    scope = categories_for_index
    pagination, records = pagy(:offset, scope, **pagy_list_options)

    return unless stale?(etag: categories_index_etag(scope, pagination, records))

    render_paginated_list(Admin::CategorySerializer, pagination: pagination, records: records)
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

  def categories_for_index
    Category
      .by_name_prefix_filter(sanitize_like_prefix_pattern(permitted_filter_name_raw))
      .order(name: name_sort_direction)
  end

  def categories_index_etag(scope, pagination, records)
    [scope, pagination.page, pagination.limit, records.map(&:cache_key_with_version)]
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
