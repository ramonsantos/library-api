# frozen_string_literal: true

module Api::SourcePointer
  module_function

  def for(attribute)
    attribute_string = attribute.to_s

    return '/data'               if attribute_string == 'data'
    return '/data/attributes'    if attribute_string == 'attributes'
    return '/data/relationships' if attribute_string == 'relationships'
    return '/data/attributes/unset' if attribute_string == 'unset'
    return "/data/attributes/set/#{attribute_string.delete_prefix('set/')}" if attribute_string.start_with?('set/')
    return "/data/attributes/set/#{attribute_string.delete_prefix('set__')}" if attribute_string.start_with?('set__')

    "/data/attributes/#{attribute_string}"
  end
end
