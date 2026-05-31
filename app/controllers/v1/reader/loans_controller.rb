# frozen_string_literal: true

class V1::Reader::LoansController < V1::Reader::BaseController
  include IndexConcern

  # GET /reader/loans
  def index
    response_body = fetch_data_and_build_index_response_body(index_scope, Reader::LoanSerializer)

    render(json: response_body, status: :ok)
  end

  private

  def index_scope
    Loan.by_reader_id_filter(
      current_reader.id
    ).by_active_filter(
      index_permitted_params.dig(:filter, :active)
    ).order(index_sort_criteria)
  end

  def index_sort_criteria
    ListSortCriteriaService.call(
      index_permitted_params[:sort],
      allowed_fields: ['borrowed_at'],
      default_order: { borrowed_at: :desc }
    )
  end

  def index_permitted_params
    params.permit(:sort, filter: [:active], page: [:offset, :limit])
  end

  def current_reader
    current_reader_user.reader
  end
end
