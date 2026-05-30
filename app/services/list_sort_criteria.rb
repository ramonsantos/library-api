# frozen_string_literal: true

class ListSortCriteria
  def self.call(sort, allowed_fields:, default_order:)
    new(sort, allowed_fields: allowed_fields, default_order: default_order).send(:call)
  end

  def initialize(sort, allowed_fields:, default_order:)
    @sort = sort
    @allowed_fields = allowed_fields
    @default_order = default_order
  end

  private

  def call
    order = parse_tokens.each_with_object({}) do |token, order_hash|
      field, direction = parse_token(token)
      order_hash[field.to_sym] = direction
    end

    order.presence || default_order
  end

  attr_reader :sort, :allowed_fields, :default_order

  def parse_tokens
    sort.to_s.split(',').map(&:strip).compact_blank
  end

  def parse_token(token)
    if token.start_with?('-')
      field = token[1..]
      direction = :desc
    else
      field = token
      direction = :asc
    end

    validate_field!(field)

    [field, direction]
  end

  def validate_field!(field)
    return if allowed_fields.include?(field)

    raise Errors::BadRequestError.new(:invalid_sort_field, :sort, field)
  end
end
