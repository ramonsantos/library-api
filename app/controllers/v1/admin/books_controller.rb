# frozen_string_literal: true

class V1::Admin::BooksController < V1::Admin::BaseController
  include IndexConcern
  include Admin::FetchResource

  # GET /admin/books
  def index
    order = ListSortCriteriaService.call(
      index_permitted_params[:sort],
      allowed_fields: ['title', 'isbn'],
      default_order: { title: :asc }
    )
    scope = Book.order(order).by_title_prefix_filter(
      index_permitted_params.dig(:filter, :title)
    ).by_isbn_filter(index_permitted_params.dig(:filter, :isbn)).includes(:cover_image_attachment)

    response_body = fetch_data_and_build_index_response_body(scope, Admin::BookSerializer)

    render(json: response_body, status: :ok)
  end

  # GET /admin/books/:id
  def show
    render(json: Admin::BookSerializer.new(book))
  end

  # POST /admin/books
  def create
    book = Book.new(book_attributes)
    book.category = category
    book.authors = authors

    book.save!

    render(json: Admin::BookSerializer.new(book), status: :created)
  end

  # PATCH /admin/books/:id
  def update
    book.update!(book_update_params)

    render(json: Admin::BookSerializer.new(book))
  end

  # DELETE /admin/books/:id
  def destroy
    book.destroy!

    head(:no_content)
  end

  private

  def index_permitted_params
    params.permit(:sort, filter: [:title, :isbn], page: [:offset, :limit])
  end

  def book
    @book ||= fetch_book
  end

  def fetch_book
    fetch_record(Book, params[:id], message: 'Book not found', model_name: 'Book')
  end

  def category
    @category ||= fetch_category
  end

  def fetch_category
    fetch_record(Category, category_id_from_params, message: 'Category not found', model_name: 'Category')
  end

  def authors
    @authors ||= fetch_authors
  end

  def fetch_authors
    Author.find(author_ids_from_params)
  rescue ActiveRecord::RecordNotFound
    raise Errors::NotFoundError.new('Author not found', 'Author', 'id')
  end

  def book_attributes
    params.require(:data).require(:attributes).permit(:title, :isbn, :description, details: {})
  end

  def book_update_params
    params.require(:data).require(:attributes).permit(:title, :description, details: {})
  end

  def category_id_from_params
    params.require(:data).require(:relationships).require(:category).require(:data).require(:id)
  end

  def author_ids_from_params
    params.dig(:data, :relationships, :authors)[:data].pluck(:id)
  end
end
