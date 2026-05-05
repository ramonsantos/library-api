# frozen_string_literal: true

class V1::Admin::AuthorsController < ApplicationController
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
    Author.find(params[:id])
  end

  def author_params
    params.require(:data).require(:attributes).permit(:name, :nationality, :biography)
  end
end
