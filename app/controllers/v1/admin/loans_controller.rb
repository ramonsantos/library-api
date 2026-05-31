# frozen_string_literal: true

class V1::Admin::LoansController < V1::Admin::BaseController
  include IndexConcern
  include Admin::FetchResource

  # GET /admin/loans
  def index
    response_body = fetch_data_and_build_index_response_body(index_scope, Admin::LoanSerializer)

    render(json: response_body, status: :ok)
  end

  # POST /admin/loans
  def create
    loan = Loan.register!(reader: reader, book_copy: book_copy)

    render(json: Admin::LoanSerializer.new(loan), status: :created)
  end

  # PATCH /admin/loans/:id/return
  def return
    loan.return!

    render(json: Admin::LoanSerializer.new(loan))
  end

  private

  def index_scope
    Loan.by_active_filter(
      index_permitted_params.dig(:filter, :active)
    ).by_reader_id_filter(
      index_permitted_params.dig(:filter, :reader_id)
    ).by_book_copy_id_filter(
      index_permitted_params.dig(:filter, :book_copy_id)
    ).then { |relation| LoanListSortService.call(relation, index_permitted_params[:sort]) }
  end

  def index_permitted_params
    params.permit(:sort, filter: [:active, :reader_id, :book_copy_id], page: [:offset, :limit])
  end

  def reader
    @reader ||= fetch_reader
  end

  def fetch_reader
    fetch_record(Reader, reader_id_from_params, message: 'Reader not found', model_name: 'Reader')
  end

  def book_copy
    @book_copy ||= fetch_book_copy
  end

  def fetch_book_copy
    fetch_record(BookCopy, book_copy_id_from_params, message: 'BookCopy not found', model_name: 'BookCopy')
  end

  def loan
    @loan ||= fetch_loan
  end

  def fetch_loan
    fetch_record(Loan, params[:id], message: 'Loan not found', model_name: 'Loan')
  end

  def reader_id_from_params
    params.require(:data).require(:relationships).require(:reader).require(:data).require(:id)
  end

  def book_copy_id_from_params
    params.require(:data).require(:relationships).require(:book_copy).require(:data).require(:id)
  end
end
