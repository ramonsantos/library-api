# frozen_string_literal: true

source 'https://rubygems.org'

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem 'rails', '8.1.3'

# Use postgresql as the database for Active Record
gem 'pg', '1.6.3'

# Use the Puma web server [https://github.com/puma/puma]
gem 'puma', '8.0.1'

# Use the database-backed adapter for Rails.cache
gem 'solid_cache', '1.0.10'

# Background jobs via Redis
gem 'sidekiq', '8.1.6'

# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', '1.24.4', require: false

# Deploy this application anywhere as a Docker container [https://kamal-deploy.org]
gem 'kamal', '2.11.0', require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem 'thruster', '0.1.20', require: false

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
gem 'benchmark', '0.5.0'
gem 'image_processing', '1.4.0'

# S3-compatible storage (MinIO, AWS S3) for Active Storage
gem 'aws-sdk-s3', '1.222.0'

# Use Rack CORS for handling Cross-Origin Resource Sharing (CORS), making cross-origin Ajax possible
gem 'rack-cors', '3.0.0'

# Use Versionist to manage API versions
gem 'versionist', '2.0.1'

# Use JSONAPI::Serializer to serialize data
gem 'jsonapi-serializer', '2.2.0'

# Use Pagy to paginate data
gem 'pagy', '43.5.4'

# Use Devise to manage authentication
gem 'devise', '5.0.4'
gem 'devise-jwt', '0.13.0'

# Use Pundit for authorization
gem 'pundit', '2.5.2'

# Soft delete for Active Record (3.0.1 on RubyGems requires activerecord < 8.1; core supports Rails 8.1)
gem 'paranoia', github: 'rubysherpas/paranoia', branch: 'core'

group :development, :test do
  gem 'debug', platforms: [:mri], require: 'debug/prelude'

  gem 'bullet',            '8.1.1'
  gem 'factory_bot_rails', '6.5.1'
  gem 'pry-byebug',        '3.12.0'
  gem 'pry-rails',         '0.3.11'
end

group :development do
  gem 'brakeman',              '8.0.4',  require: false
  gem 'bundler-audit',         '0.9.3',  require: false
  gem 'reek',                  '6.5.0',  require: false
  gem 'rubocop',               '1.86.2', require: false
  gem 'rubocop-factory_bot',   '2.28.0', require: false
  gem 'rubocop-performance',   '1.26.1', require: false
  gem 'rubocop-rails',         '2.34.3', require: false
  gem 'rubocop-rspec',         '3.10.1',  require: false
  gem 'rubocop-rspec_rails',   '2.32.0', require: false
  gem 'rubocop-thread_safety', '0.7.3',  require: false
  gem 'ruby-lsp-brakeman',               require: false
  gem 'ruby-lsp-factory_bot',            require: false
  gem 'ruby-lsp-rspec',                  require: false
end

group :test do
  gem 'rspec-rails',      '8.0.4'
  gem 'shoulda-matchers', '7.0.1'
  gem 'simplecov',        '0.22.0'
  gem 'timecop',          '0.9.11'
end
