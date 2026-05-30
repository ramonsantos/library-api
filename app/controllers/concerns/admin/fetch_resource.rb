# frozen_string_literal: true

module Admin::FetchResource
  extend ActiveSupport::Concern

  private

  def fetch_record(model, id, message:, model_name:, identifier: 'id')
    model.find(id)
  rescue ActiveRecord::RecordNotFound
    raise Errors::NotFoundError.new(message, model_name, identifier)
  end
end
