# Test Suite Documentation

This directory contains the comprehensive test suite for the School Open House Tracker application.

## Setup

Before running tests, make sure you have:

1. Installed all dependencies:
   ```bash
   bundle install
   ```

2. Set up the test database:
   ```bash
   rails db:create RAILS_ENV=test
   rails db:schema:load RAILS_ENV=test
   ```

## Running Tests

### Run all tests
```bash
bundle exec rspec
```

### Run specific test files
```bash
# Models
bundle exec rspec spec/models/school_spec.rb
bundle exec rspec spec/models/user_spec.rb
bundle exec rspec spec/models/match_spec.rb
bundle exec rspec spec/models/subscription_spec.rb

# Controllers
bundle exec rspec spec/controllers/schools_controller_spec.rb
bundle exec rspec spec/controllers/sessions_controller_spec.rb
bundle exec rspec spec/controllers/users_controller_spec.rb

# Services
bundle exec rspec spec/services/website_scraper_service_spec.rb
bundle exec rspec spec/services/notification_service_spec.rb

# Mailers
bundle exec rspec spec/mailers/user_mailer_spec.rb

# Routing
bundle exec rspec spec/routing/routes_spec.rb
```

### Run tests by type
```bash
bundle exec rspec spec/models
bundle exec rspec spec/controllers
bundle exec rspec spec/services
bundle exec rspec spec/mailers
```

### Run tests with specific formats
```bash
# Documentation format (default)
bundle exec rspec --format documentation

# Progress format (dots)
bundle exec rspec --format progress

# HTML output
bundle exec rspec --format html --out rspec_results.html
```

### Run only failed tests
```bash
bundle exec rspec --only-failures
```

### Run tests matching a specific pattern
```bash
bundle exec rspec --example "validates presence"
```

## Test Coverage

The test suite includes:

### Models (4 files)
- **School**: Validations, associations, and `recent_matches` method
- **User**: Validations, authentication, and subscription methods
- **Match**: Validations, scopes (unnotified, recent), and notification status
- **Subscription**: Validations and uniqueness constraints

### Controllers (3 files)
- **SchoolsController**: CRUD operations, authentication requirements, subscribe/unsubscribe
- **SessionsController**: Login, logout, authentication flows
- **UsersController**: Registration, profile viewing, authentication

### Services (2 files)
- **WebsiteScraperService**: Web scraping, phrase detection, error handling, HTTP mocking
- **NotificationService**: Email notifications, match grouping, error handling

### Mailers (1 file)
- **UserMailer**: Email formatting, headers, content verification

### Routing (1 file)
- All application routes verification

## Test Structure

### Factories
Located in `spec/factories/`, these provide test data generation using FactoryBot:
- `schools.rb` - School factory with Faker data
- `users.rb` - User factory with authentication
- `matches.rb` - Match factory for test phrases
- `subscriptions.rb` - Subscription factory for user-school relationships

### Support Files
Located in `spec/support/`:
- `controller_helpers.rb` - Authentication helpers for controller tests

### Configuration
- `.rspec` - RSpec command line options
- `spec/spec_helper.rb` - Basic RSpec configuration
- `spec/rails_helper.rb` - Rails-specific configuration, FactoryBot, Shoulda Matchers

## Testing Tools

### RSpec
Primary testing framework for behavior-driven development.

### FactoryBot
Provides fixtures replacement with flexible test data generation.

### Faker
Generates realistic fake data for testing.

### Shoulda Matchers
Simplifies testing of common Rails functionality (validations, associations).

### WebMock
Stubs HTTP requests to test external service integrations without making real requests.

### VCR
Records HTTP interactions for playback in tests (configured but not currently used).

## Best Practices

1. **Keep tests isolated**: Each test should be independent and not rely on other tests
2. **Use factories**: Generate test data with FactoryBot instead of manual creation
3. **Mock external services**: Use WebMock to avoid real HTTP requests in tests
4. **Test behavior, not implementation**: Focus on what the code does, not how
5. **Use descriptive names**: Test names should clearly describe what is being tested
6. **Follow AAA pattern**: Arrange (setup), Act (execute), Assert (verify)

## Continuous Integration

Tests are automatically run on GitHub Actions for:
- Push to master/main branch
- Pull requests to master/main branch

See `.github/workflows/test.yml` for CI configuration.

## Debugging Tests

### Use pry for debugging
Add `binding.pry` in your test or code:
```ruby
it 'does something' do
  binding.pry  # Execution will pause here
  expect(something).to be_truthy
end
```

### Run with backtrace
```bash
bundle exec rspec --backtrace
```

### Run with warnings
```bash
bundle exec rspec --warnings
```

### Check for slow tests
```bash
bundle exec rspec --profile 10
```

## Troubleshooting

### Database issues
```bash
# Reset test database
rails db:drop RAILS_ENV=test
rails db:create RAILS_ENV=test
rails db:schema:load RAILS_ENV=test
```

### Factory issues
```bash
# Test factories in Rails console
rails c test
FactoryBot.create(:school)
```

### WebMock issues
If you need to allow real HTTP requests temporarily:
```ruby
WebMock.allow_net_connect!
```

## Future Enhancements

Consider adding:
- Integration tests with Capybara for full user flows
- System tests for JavaScript interactions
- Performance tests for scraping operations
- API tests if REST API endpoints are added
- Test coverage reporting with SimpleCov


