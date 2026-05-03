# frozen_string_literal: true

class V1::Admin::CategoriesController < ApplicationController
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
    Category.find(params[:id])
  end

  def category_params
    params.require(:data).require(:attributes).permit(:code, :name)
  end
end
