# frozen_string_literal: true

module Api::SourcePointer
  module_function

  def for(attribute)
    return '/data'               if attribute == :data
    return '/data/attributes'    if attribute == :attributes
    return '/data/relationships' if attribute == :relationships

    "/data/attributes/#{attribute}"
  end
end
