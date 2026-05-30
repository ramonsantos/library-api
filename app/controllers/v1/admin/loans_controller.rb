# frozen_string_literal: true

class V1::Admin::LoansController < ApplicationController
  before_action :authenticate_admin_user!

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

  def reader
    @reader ||= fetch_reader
  end

  def fetch_reader
    Reader.find(reader_id_from_params)
  rescue ActiveRecord::RecordNotFound
    raise Errors::NotFoundError.new('Reader not found', 'Reader', 'id')
  end

  def book_copy
    @book_copy ||= fetch_book_copy
  end

  def fetch_book_copy
    BookCopy.find(book_copy_id_from_params)
  rescue ActiveRecord::RecordNotFound
    raise Errors::NotFoundError.new('BookCopy not found', 'BookCopy', 'id')
  end

  def loan
    @loan ||= fetch_loan
  end

  def fetch_loan
    Loan.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    raise Errors::NotFoundError.new('Loan not found', 'Loan', 'id')
  end

  def reader_id_from_params
    params.require(:data).require(:relationships).require(:reader).require(:data).require(:id)
  end

  def book_copy_id_from_params
    params.require(:data).require(:relationships).require(:book_copy).require(:data).require(:id)
  end
end
