# School Open House Tracker

A Rails web application that tracks "Tag der offenen Tür" (Open House Days) announcements on school websites and notifies registered users when new events are found.

## Features

- **School Management**: Add and manage schools with their basic information (name, address, website)
- **Web Scraping**: Automatically parse school websites for open house announcements
- **User Registration**: Users can create accounts and subscribe to schools
- **Email Notifications**: Automatic email notifications when new open house events are found
- **Phrase Detection**: Searches for various German phrases related to open house events:
  - "Tag der offenen Tür"
  - "Tage der offenen Tür"
  - "Tag der offenen Türe"
  - "Tage der offenen Türe"
  - "Offene Tür"
  - "Offene Türe"
  - "Informationstag"
  - "Informationsabend"
  - "Schnuppertag"
  - "Kennenlernabend"

## Technology Stack

- **Framework**: Ruby on Rails 7.2
- **Database**: SQLite3
- **Templates**: HAML (cleaner than ERB)
- **Web Scraping**: HTTParty + Nokogiri
- **Authentication**: Custom implementation with bcrypt
- **Email**: Rails ActionMailer
- **Styling**: Custom CSS

## Setup Instructions

1. **Clone and Setup**:
   ```bash
   cd school_open_house_tracker
   bundle install
   ```

2. **Database Setup**:
   ```bash
   rails db:create
   rails db:migrate
   rails db:seed
   ```

3. **Start the Server**:
   ```bash
   rails server
   ```

4. **Access the Application**:
   - Open http://localhost:3000
   - Sample login: `test@example.com` / `password123`

## Usage

### For Users

1. **Sign Up**: Create an account with your email and password
2. **Browse Schools**: View the list of available schools
3. **Subscribe**: Subscribe to schools you're interested in
4. **Get Notified**: Receive email notifications when new open house events are found

### For Administrators

1. **Add Schools**: Add new schools with their website URLs
2. **Run Scraping**: Use rake tasks to check school websites
3. **Send Notifications**: Process and send email notifications

## Rake Tasks

### Web Scraping

```bash
# Check all school websites for open house announcements
rails scraping:check_schools

# Test scraping for a specific school
rails scraping:test_school[SCHOOL_ID]
```

### Notifications

```bash
# Send notifications for new matches
rails notifications:send_new_matches

# Send a test notification
rails notifications:test_notification[USER_ID,SCHOOL_ID]
```

## Models

- **School**: Stores school information and website URLs
- **User**: User accounts with authentication
- **Match**: Records of found phrases on school websites
- **Subscription**: Join table linking users to schools they follow

## Services

- **WebsiteScraperService**: Handles web scraping and phrase detection
- **NotificationService**: Manages email notifications to users

## API Endpoints

The application provides a web interface with the following main routes:

- `/` - Home page with recent schools and matches
- `/schools` - List all schools
- `/schools/new` - Add a new school (requires login)
- `/schools/:id` - View school details and subscribe/unsubscribe
- `/login` - User login
- `/signup` - User registration

## Development

### Adding New Search Phrases

Edit the `TARGET_PHRASES` constant in `app/services/website_scraper_service.rb`:

```ruby
TARGET_PHRASES = [
  "Tag der offenen Tür",
  "Your new phrase here"
].freeze
```

### Customizing Email Templates

Edit the email templates in `app/views/user_mailer/`:
- `new_matches_notification.html.erb` - HTML email template
- `new_matches_notification.text.erb` - Plain text email template

### Background Jobs (Future Enhancement)

Currently, scraping and notifications are run via rake tasks. For production use, consider implementing background jobs with:
- Sidekiq
- Cron jobs
- Whenever gem for scheduling

## Testing

### Automated Test Suite

The application includes a **comprehensive RSpec test suite** with 150+ test examples covering:

- ✅ **Models**: Validations, associations, and business logic
- ✅ **Controllers**: Authentication, authorization, and CRUD operations
- ✅ **Services**: Web scraping and notification delivery
- ✅ **Mailers**: Email formatting and content
- ✅ **Routes**: All application routes

**Quick Start:**
```bash
# Install dependencies and setup test database
bin/setup_tests

# Or manually:
bundle install
rails db:create RAILS_ENV=test
rails db:schema:load RAILS_ENV=test

# Run all tests
bundle exec rspec

# Run with documentation format
bundle exec rspec --format documentation
```

**Test Technologies:**
- RSpec for testing framework
- FactoryBot for test data generation
- WebMock for HTTP request stubbing
- Shoulda Matchers for Rails testing shortcuts
- GitHub Actions for CI/CD

For detailed testing documentation, see:
- **TESTING.md** - Quick reference guide
- **spec/README.md** - Comprehensive testing documentation
- **spec/TEST_SUMMARY.md** - Test suite overview

### Sample Data

The application also includes sample data for manual testing:
- 3 sample schools with German names and addresses
- 1 test user account
- Sample matches to demonstrate the notification system

## Security Considerations

- User passwords are encrypted with bcrypt
- CSRF protection enabled
- Input validation on all forms
- Respectful web scraping with delays between requests

## Future Enhancements

- Background job processing for automated scraping
- Admin dashboard for managing schools and users
- More sophisticated text analysis for better phrase detection
- Integration with school calendar systems
- Mobile app support
- Multi-language support

## Testing

For comprehensive information about the test suite:
- **[TESTING.md](TESTING.md)** - Quick reference guide
- **[TEST_FILES_CREATED.md](TEST_FILES_CREATED.md)** - Complete file listing
- **[spec/TEST_SUMMARY.md](spec/TEST_SUMMARY.md)** - Test suite overview
- **[spec/CHECKLIST.md](spec/CHECKLIST.md)** - Maintenance checklist

Run tests with:
```bash
bundle exec rspec
```

## License

This project is created for educational purposes.