# frozen_string_literal: true

class ListPaginationLinks
  def self.call(pagy, path, query_parameters)
    new(pagy, path, query_parameters).send(:call)
  end

  def initialize(pagy, path, query_parameters)
    @pagy = pagy
    @path = path
    @query_parameters = query_parameters
  end

  private

  def call
    limit = pagy.limit

    {
      first: pagination_link_href(build_collection_url(1, limit)),
      last: pagination_link_href(build_collection_url(pagy.last, limit)),
      next: pagination_link_href(pagy.next ? build_collection_url(pagy.next, limit) : nil),
      prev: pagination_link_href(pagy.previous ? build_collection_url(pagy.previous, limit) : nil)
    }
  end

  attr_reader :pagy, :path, :query_parameters

  def build_collection_url(page_offset, limit)
    query = base_query_params
    page_hash = (query['page'] || {}).stringify_keys.merge('offset' => page_offset, 'limit' => limit)
    query['page'] = page_hash

    "#{path}?#{CGI.unescape(Rack::Utils.build_nested_query(query))}"
  end

  def base_query_params
    query_parameters.deep_dup.tap do |query_params|
      query_params.delete('page')
    end
  end

  def pagination_link_href(href)
    href.present? ? { href: href } : nil
  end
end
