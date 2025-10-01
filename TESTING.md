# Testing Guide for School Open House Tracker

## Overview

This project includes a comprehensive test suite using RSpec, covering models, controllers, services, mailers, and routing.

## Quick Start

```bash
# Install dependencies
bundle install

# Set up test database
rails db:create RAILS_ENV=test
rails db:schema:load RAILS_ENV=test

# Run all tests
bundle exec rspec

# Run tests with coverage
bundle exec rspec --format documentation
```

## Test Suite Statistics

### Test Files
- **Models**: 4 spec files (School, User, Match, Subscription)
- **Controllers**: 3 spec files (Schools, Sessions, Users)
- **Services**: 2 spec files (WebsiteScraperService, NotificationService)
- **Mailers**: 1 spec file (UserMailer)
- **Routing**: 1 spec file
- **Helpers**: 1 spec file

### Total Coverage
- **~150+ test examples** covering:
  - Model validations and associations
  - Controller authentication and authorization
  - Web scraping with HTTP mocking
  - Email notification system
  - User authentication flows
  - Subscription management

## Test Structure

```
spec/
├── controllers/
│   ├── schools_controller_spec.rb
│   ├── sessions_controller_spec.rb
│   └── users_controller_spec.rb
├── factories/
│   ├── schools.rb
│   ├── users.rb
│   ├── matches.rb
│   └── subscriptions.rb
├── helpers/
│   └── application_helper_spec.rb
├── mailers/
│   └── user_mailer_spec.rb
├── models/
│   ├── school_spec.rb
│   ├── user_spec.rb
│   ├── match_spec.rb
│   └── subscription_spec.rb
├── routing/
│   └── routes_spec.rb
├── services/
│   ├── website_scraper_service_spec.rb
│   └── notification_service_spec.rb
├── support/
│   └── controller_helpers.rb
├── rails_helper.rb
├── spec_helper.rb
└── README.md
```

## Key Testing Features

### 1. Factory-Based Test Data
Using FactoryBot with Faker for realistic test data:

```ruby
create(:school)  # Creates a school with fake name, address, website
create(:user)    # Creates a user with fake email and name
create(:match)   # Creates a match with test phrase
```

### 2. HTTP Request Mocking
WebMock is configured to stub external HTTP requests:

```ruby
stub_request(:get, school.website)
  .to_return(status: 200, body: html_content)
```

### 3. Authentication Helpers
Controller tests include authentication helpers:

```ruby
login_user(user)   # Simulates logged-in user
logout_user        # Clears session
```

### 4. Shoulda Matchers
Simplified testing for common Rails patterns:

```ruby
it { should validate_presence_of(:name) }
it { should have_many(:matches) }
```

## Running Specific Tests

### By File
```bash
bundle exec rspec spec/models/school_spec.rb
bundle exec rspec spec/controllers/schools_controller_spec.rb
```

### By Line Number
```bash
bundle exec rspec spec/models/school_spec.rb:15
```

### By Description
```bash
bundle exec rspec --example "validates presence"
```

### By Directory
```bash
bundle exec rspec spec/models
bundle exec rspec spec/controllers
```

## What's Tested

### Models
- ✅ All validations (presence, format, uniqueness)
- ✅ All associations (has_many, belongs_to, through)
- ✅ Custom methods (subscribe_to, unsubscribe_from, recent_matches)
- ✅ Scopes (unnotified, recent)
- ✅ Password authentication (has_secure_password)

### Controllers
- ✅ CRUD operations
- ✅ Authentication requirements
- ✅ Authorization checks
- ✅ Flash messages
- ✅ Redirects
- ✅ Subscribe/unsubscribe actions
- ✅ Login/logout flows

### Services
- ✅ Web scraping functionality
- ✅ Phrase detection logic
- ✅ HTTP error handling
- ✅ Timeout handling
- ✅ Email notification delivery
- ✅ Match grouping by school
- ✅ Notification marking

### Mailers
- ✅ Email headers (subject, to, from)
- ✅ Email body content
- ✅ Variable interpolation

### Routes
- ✅ All RESTful routes
- ✅ Custom member routes (subscribe, unsubscribe)
- ✅ Authentication routes (login, logout, signup)
- ✅ Root route

## Continuous Integration

GitHub Actions workflow is configured at `.github/workflows/test.yml`:

- Runs on push to master/main
- Runs on pull requests
- Includes security scanning with Brakeman

## Best Practices Followed

1. **Isolation**: Each test is independent
2. **DRY**: Factories reduce duplication
3. **Descriptive**: Clear test names and descriptions
4. **Fast**: Mocked external dependencies
5. **Comprehensive**: High coverage of critical paths
6. **Maintainable**: Well-organized structure

## Common Commands

```bash
# Run all tests
bundle exec rspec

# Run with documentation format
bundle exec rspec --format documentation

# Run only failures from last run
bundle exec rspec --only-failures

# Show 10 slowest tests
bundle exec rspec --profile 10

# Run with warnings
bundle exec rspec --warnings

# Generate HTML report
bundle exec rspec --format html --out rspec_results.html
```

## Debugging Tests

### Using Pry
Add `binding.pry` to pause execution:

```ruby
it 'does something' do
  user = create(:user)
  binding.pry  # Debugger will stop here
  expect(user).to be_valid
end
```

### Verbose Output
```bash
bundle exec rspec --format documentation --backtrace
```

### Test Database Console
```bash
rails console test
```

## Adding New Tests

### 1. Create a new spec file
```ruby
# spec/models/new_model_spec.rb
require 'rails_helper'

RSpec.describe NewModel, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:name) }
  end
end
```

### 2. Create factory if needed
```ruby
# spec/factories/new_models.rb
FactoryBot.define do
  factory :new_model do
    name { Faker::Name.name }
  end
end
```

### 3. Run the new test
```bash
bundle exec rspec spec/models/new_model_spec.rb
```

## Troubleshooting

### Database Issues
```bash
# Reset test database
rails db:drop RAILS_ENV=test
rails db:create RAILS_ENV=test
rails db:schema:load RAILS_ENV=test
```

### Pending Migrations
```bash
rails db:migrate RAILS_ENV=test
```

### Factory Errors
Test factories in console:
```bash
rails console test
FactoryBot.create(:school)
```

### WebMock Blocking Real Requests
This is intentional. Add stubs for any external requests:
```ruby
stub_request(:get, "https://example.com")
  .to_return(status: 200, body: "response")
```

## Test Coverage Goals

Current coverage targets:
- Models: ~100% (critical business logic)
- Controllers: ~90% (main user flows)
- Services: ~95% (complex logic and error handling)
- Mailers: ~100% (email delivery)

## Future Enhancements

Consider adding:
- [ ] SimpleCov for coverage reporting
- [ ] Capybara for integration tests
- [ ] System tests for JavaScript
- [ ] Request specs for API endpoints
- [ ] Performance tests for scraping
- [ ] Database cleaner configuration
- [ ] Parallel test execution

## Resources

- [RSpec Documentation](https://rspec.info/)
- [FactoryBot Documentation](https://github.com/thoughtbot/factory_bot)
- [Shoulda Matchers Documentation](https://github.com/thoughtbot/shoulda-matchers)
- [WebMock Documentation](https://github.com/bblimke/webmock)
- [Testing Rails Applications Guide](https://guides.rubyonrails.org/testing.html)

---

For more details, see `spec/README.md`.


