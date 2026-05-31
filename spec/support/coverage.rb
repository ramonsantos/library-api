# frozen_string_literal: true

require 'simplecov'

SimpleCov.start('rails') do
  groups.delete('Channels')
  groups.delete('Helpers')

  add_group('Services', 'app/services')
  add_group('Serializers', 'app/serializers')
  add_group('Validators', 'app/validators')
  add_group('Policies', 'app/policies')

  add_filter(
    [
      'app/channels',
      'app/jobs/application_job.rb',
      'app/mailers/application_mailer.rb'
    ]
  )
end
