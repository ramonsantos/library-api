# frozen_string_literal: true

class V1::Admin::CategoriesController < ApplicationController
  include Admin::PaginatedJsonApiListing
  include Admin::FetchResource

  before_action :authenticate_admin_user!

  # GET /admin/categories
  def index
    scope = name_filtered_scope(Category)
    pagination, records = pagy(:offset, scope, **pagy_list_options)

    return unless stale?(etag: collection_index_etag(scope, pagination, records))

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

  def category
    @category ||= fetch_category
  end

  def fetch_category
    fetch_record(Category, params[:id], message: 'Category not found', model_name: 'Category')
  end

  def category_params
    params.require(:data).require(:attributes).permit(:code, :name)
  end
end
