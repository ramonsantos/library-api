# frozen_string_literal: true

class V1::Admin::CategoriesController < ApplicationController
  # POST /admin/categories
  def create
    category = Category.create!(category_params)

    render(json: Admin::CategorySerializer.new(category), status: :created)
  rescue ActiveRecord::RecordNotUnique => error
    raise Errors::ConflictError.new(error.message, 'category')
  end

  private

  def category_params
    params.require(:data).require(:attributes).permit(:code, :name)
  end
end
