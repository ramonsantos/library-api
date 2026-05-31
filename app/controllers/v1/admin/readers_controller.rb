# frozen_string_literal: true

class V1::Admin::ReadersController < V1::Admin::BaseController
  include Admin::FetchResource

  # POST /admin/readers
  def create
    reader = Reader.create!(reader_params)

    render(json: Admin::ReaderSerializer.new(reader), status: :created)
  end

  # PATCH /admin/readers/:id/deactivate
  def deactivate
    reader.deactivate!

    render(json: Admin::ReaderSerializer.new(reader), status: :accepted)
  end

  private

  def reader
    @reader ||= fetch_reader
  end

  def fetch_reader
    fetch_record(Reader, params[:id], message: 'Reader not found', model_name: 'Reader')
  end

  def reader_params
    params.require(:data).require(:attributes).permit(:name, :email, :cpf, :card_number)
  end
end
