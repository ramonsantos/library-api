# frozen_string_literal: true

class V1::Admin::AuthorsController < ApplicationController
  # POST /admin/authors
  def create
    author = Author.create!(author_params)

    render(json: Admin::AuthorSerializer.new(author), status: :created)
  end

  private

  def author_params
    params.require(:data).require(:attributes).permit(:name, :nationality, :biography)
  end
end
