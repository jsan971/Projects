# frozen_string_literal: true

SimpleCov.configure do
  load_profile 'rails'
  enable_coverage :branch

  # Unused/empty exclusions. Readd as needed.
  skip 'app/mailers/'
  skip 'app/controllers/application_controller.rb'
  skip 'app/models/application_record.rb'
  skip 'app/helpers/application_helper.rb'
  skip 'app/jobs/application_job.rb'
  minimum_coverage 80 unless ENV['SKIP_COVERAGE_MINIMUM']
end
