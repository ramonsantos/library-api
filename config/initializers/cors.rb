# frozen_string_literal: true

Rails.application.config.middleware.insert_before(0, Rack::Cors) do
  allow do
    origins(
      if Rails.env.production?
        ENV.fetch('CORS_ORIGINS', '').split(',').map(&:strip).compact_blank
      else
        '*'
      end
    )

    resource(
      '*',
      headers: :any,
      expose: ['Authorization'],
      methods: [:get, :post, :patch, :put, :delete]
    )
  end
end
