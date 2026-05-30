# frozen_string_literal: true

class V1::Admin::ReadersController < ApplicationController
  before_action :authenticate_admin_user!

  # POST /admin/readers
  def create
    reader = Reader.create!(reader_params)

    render(json: Admin::ReaderSerializer.new(reader), status: :created)
  rescue ActiveRecord::RecordNotUnique => error
    raise Errors::ConflictError.new(error.message, 'reader')
  end

  private

  def reader_params
    params.require(:data).require(:attributes).permit(:name, :email, :cpf, :card_number)
  end
end
