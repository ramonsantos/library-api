# frozen_string_literal: true

module Api::I18nErrorEntry
  module_function

  def build(scope, interpolations = {}, source: {})
    code = I18n.t("#{scope}.code")

    {
      title: I18n.t("#{scope}.title", **interpolations),
      detail: I18n.t("#{scope}.detail", **interpolations),
      code: code,
      source: source
    }
  end
end
