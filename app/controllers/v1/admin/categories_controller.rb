# frozen_string_literal: true

class V1::Admin::CategoriesController < ApplicationController
  include Pagy::Method

  # GET /admin/categories
  def index
    scope = categories_for_index
    pagination, records = pagy(:offset, scope, **pagy_list_options)

    return unless stale?(etag: categories_index_etag(scope, pagination, records))

    render_paginated_list(Admin::CategorySerializer, pagination: pagination, records: records)
  end

  # POST /admin/categories
  def create
    category = Category.create!(category_params)

    render(json: Admin::CategorySerializer.new(category), status: :created)
  rescue ActiveRecord::RecordNotUnique => error
    raise Errors::ConflictError.new(error.message, 'category')
  end

  # PATCH /admin/categories/:id
  def update
    category.update!(category_params)

    render(json: Admin::CategorySerializer.new(category))
  rescue ActiveRecord::RecordNotUnique => error
    raise Errors::ConflictError.new(error.message, 'category')
  end

  # DELETE /admin/categories/:id
  def destroy
    category.destroy!

    head(:no_content)
  end

  private

  def categories_for_index
    Category
      .by_name_prefix_filter(sanitize_like_prefix_pattern(permitted_category_name_raw))
      .order(name: name_sort_direction)
  end

  def render_paginated_list(serializer_class, pagination:, records:, serializer_options: {})
    document = serializer_class.new(records, { is_collection: true }.merge(serializer_options)).serializable_hash

    render(
      json: document.merge(
        metadata: list_pagination_metadata(pagination),
        links: list_pagination_links(pagination)
      )
    )
  end

  def categories_index_etag(scope, pagination, records)
    [scope, pagination.page, pagination.limit, records.map(&:cache_key_with_version)]
  end

  def pagy_list_options
    {
      jsonapi: true,
      page_key: 'offset',
      limit_key: 'limit',
      limit: Pagy::OPTIONS[:limit],
      max_limit: Pagy::OPTIONS[:max_limit]
    }
  end

  def list_pagination_metadata(pagy)
    {
      total_count: pagy.count,
      total_pages: pagy.pages,
      current_page_items: pagy.in
    }
  end

  def list_pagination_links(pagy)
    limit = pagy.limit

    {
      first: pagination_link_href(build_list_collection_url(1, limit)),
      last: pagination_link_href(build_list_collection_url(pagy.last, limit)),
      next: pagination_link_href(pagy.next ? build_list_collection_url(pagy.next, limit) : nil),
      prev: pagination_link_href(pagy.previous ? build_list_collection_url(pagy.previous, limit) : nil)
    }
  end

  def pagination_link_href(href)
    href.present? ? { href: href } : nil
  end

  def build_list_collection_url(page_offset, limit)
    query = list_base_query_params
    page_hash = (query['page'] || {}).stringify_keys.merge('offset' => page_offset, 'limit' => limit)
    query['page'] = page_hash

    "#{request.path}?#{CGI.unescape(Rack::Utils.build_nested_query(query))}"
  end

  def list_base_query_params
    request.query_parameters.deep_dup.tap do |query_params|
      query_params.delete('page')
    end
  end

  def list_permitted_query_params
    params.permit(:sort, page: %i[offset limit], filter: [:name])
  end

  def permitted_category_name_raw
    slice = list_permitted_query_params[:filter]
    return nil if slice.blank?

    slice[:name]
  end

  def name_sort_direction
    token = permitted_sort_token
    return :asc if token.blank?

    return :desc if token.casecmp('-name').zero?

    return :asc if token.casecmp('name').zero?

    :asc
  end

  def permitted_sort_token
    raw = list_permitted_query_params[:sort]
    raw.to_s.strip.split(',').first&.strip
  end

  def sanitize_like_prefix_pattern(raw)
    stripped = raw.to_s.strip
    return nil if stripped.blank?

    ActiveRecord::Base.sanitize_sql_like(stripped)
  end

  def category
    @category ||= fetch_category
  end

  def fetch_category
    Category.find(params[:id])
  end

  def category_params
    params.require(:data).require(:attributes).permit(:code, :name)
  end
end
