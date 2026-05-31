# frozen_string_literal: true

class V1::Reader::BooksController < V1::Reader::BaseController
  include IndexConcern
  include BooksIndexConcern

  # GET /reader/books
  def index
    response_body = fetch_data_and_build_index_response_body(index_scope, Reader::BookSerializer)

    render(json: response_body, status: :ok)
  end

  private

  def index_permitted_params
    params.permit(:sort, filter: [:title, :isbn], page: [:offset, :limit])
  end
end
