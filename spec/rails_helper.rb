# frozen_string_literal: true

ENV['RAILS_ENV'] ||= 'test'

require 'spec_helper'
require_relative '../config/environment'

abort('The Rails environment is running in production mode!') if Rails.env.production?

require 'rspec/rails'

Rails.root.glob('spec/support/**/*.rb').each { |f| require f }

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => error
  abort(error.to_s.strip)
end

RSpec.configure do |config|
  config.use_transactional_fixtures = true
  config.filter_rails_from_backtrace!

  # Fixtures
  config.fixture_paths = [
    Rails.root.join('spec/fixtures')
  ]

  # FactoryBot
  config.include FactoryBot::Syntax::Methods

  # Devise
  config.include HeadersAuthorization, type: :request
end
