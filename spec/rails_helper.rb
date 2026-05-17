# frozen_string_literal: true

ENV['RAILS_ENV'] ||= 'test'

require 'spec_helper'
require_relative 'support/coverage'
require_relative '../config/environment'

abort('The Rails environment is running in production mode!') if Rails.env.production?

require 'rspec/rails'

require_relative 'support/database_cleaner'
require_relative 'support/headers_authorization'
require_relative 'support/request_helper'
require_relative 'support/matchers/be_correct_response'
require_relative 'support/shoulda_matchers'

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
