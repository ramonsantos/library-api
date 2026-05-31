# frozen_string_literal: true

class LoanListSortService < ApplicationService
  ALLOWED_FIELDS = ['returned', 'borrowed_at'].freeze
  DEFAULT_ORDER = { borrowed_at: :desc }.freeze

  def initialize(scope, sort)
    super()
    @scope = scope
    @sort = sort
  end

  private

  def call
    criteria = ListSortCriteriaService.call(
      sort,
      allowed_fields: ALLOWED_FIELDS,
      default_order: DEFAULT_ORDER
    )

    apply_criteria(criteria)
  end

  attr_reader :scope, :sort

  def apply_criteria(criteria)
    criteria.reduce(scope) do |relation, (field, direction)|
      case field.to_sym
      when :borrowed_at
        relation.order(borrowed_at: direction)
      when :returned
        relation.order(returned_order_clause(direction))
      else
        relation
      end
    end
  end

  def returned_order_clause(direction)
    case direction
    when :asc
      Arel.sql('returned_at ASC NULLS FIRST')
    when :desc
      Arel.sql('returned_at ASC NULLS LAST')
    end
  end
end
