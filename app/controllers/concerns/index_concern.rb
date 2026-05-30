# frozen_string_literal: true

module IndexConcern
  extend ActiveSupport::Concern

  include Pagy::Method

  private

  def fetch_data_and_build_index_response_body(scope, serializer_class)
    pagination, records = pagy(:offset, scope, **pagy_list_options)

    serializer_class.new(records, { is_collection: true }).serializable_hash.tap do |body|
      body[:links] = ListPaginationLinksService.call(pagination, request.path, request.query_parameters)
      body[:metadata] = ListPaginationMetadataService.call(pagination)
    end
  end

  def pagy_list_options
    {
      page_key: 'offset',
      limit_key: 'limit'
    }
  end
end
