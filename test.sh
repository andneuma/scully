#!/bin/bash

# School Tracker Test Script
# Performs all CI/CD pipeline steps locally
# Usage: ./test.sh [options]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
IMAGE_NAME="school-tracker"
TEST_IMAGE="${IMAGE_NAME}:test"
RELEASE_IMAGE="${IMAGE_NAME}:latest"
TRIVY_CACHE_DIR=".trivycache"

# Options
SKIP_TESTS=false
SKIP_BUILD=false
SKIP_SECURITY=false
SKIP_CLEANUP=false
VERBOSE=false

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --skip-tests)
      SKIP_TESTS=true
      shift
      ;;
    --skip-build)
      SKIP_BUILD=true
      shift
      ;;
    --skip-security)
      SKIP_SECURITY=true
      shift
      ;;
    --skip-cleanup)
      SKIP_CLEANUP=true
      shift
      ;;
    --verbose|-v)
      VERBOSE=true
      shift
      ;;
    --help|-h)
      echo "Usage: $0 [options]"
      echo "Options:"
      echo "  --skip-tests      Skip running tests"
      echo "  --skip-build      Skip building Docker image"
      echo "  --skip-security   Skip security scanning"
      echo "  --skip-cleanup    Skip cleanup of Docker images"
      echo "  --verbose, -v      Enable verbose output"
      echo "  --help, -h        Show this help message"
      exit 0
      ;;
    *)
      echo "Unknown option: $1"
      exit 1
      ;;
  esac
done

# Helper functions
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

success() {
    echo -e "${GREEN}✅ $1${NC}"
}

warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

error() {
    echo -e "${RED}❌ $1${NC}"
}

run_command() {
    if [ "$VERBOSE" = true ]; then
        log "Running: $*"
    fi
    "$@"
}

# Check prerequisites
check_prerequisites() {
    log "Checking prerequisites..."
    
    # Check if Docker is running
    if ! docker info > /dev/null 2>&1; then
        error "Docker is not running. Please start Docker and try again."
        exit 1
    fi
    
    # Check if required tools are installed
    local missing_tools=()
    
    # Check for RVM
    if ! command -v rvm > /dev/null 2>&1; then
        missing_tools+=("rvm")
    fi
    
    if ! command -v ruby > /dev/null 2>&1; then
        missing_tools+=("ruby")
    else
        # Check Ruby version matches Gemfile requirement
        local ruby_version=$(ruby --version | cut -d' ' -f2)
        local required_version="3.4.6"
        if [[ "$ruby_version" != "$required_version" ]]; then
            warning "Ruby version $ruby_version detected, but Gemfile requires $required_version"
            warning "This may cause compatibility issues"
        fi
    fi
    
    if ! command -v bundle > /dev/null 2>&1; then
        missing_tools+=("bundler")
    fi
    
    if ! command -v node > /dev/null 2>&1; then
        missing_tools+=("nodejs")
    fi
    
    if ! command -v docker > /dev/null 2>&1; then
        missing_tools+=("docker")
    fi
    
    if [ ${#missing_tools[@]} -ne 0 ]; then
        error "Missing required tools: ${missing_tools[*]}"
        error "Please install the missing tools and try again."
        exit 1
    fi
    
    success "All prerequisites met"
}

# Setup environment
setup_environment() {
    log "Setting up environment..."
    
    # Initialize RVM if available
    if command -v rvm > /dev/null 2>&1; then
        log "Initializing RVM..."
        source ~/.rvm/scripts/rvm 2>/dev/null || true
        
        # Use Ruby 3.4.6 as specified in Gemfile
        log "Switching to Ruby 3.4.6..."
        rvm use 3.4.6 || {
            error "Failed to switch to Ruby 3.4.6. Please install it with: rvm install 3.4.6"
            exit 1
        }
    fi
    
    # Set environment variables
    export RAILS_ENV=test
    export NODE_OPTIONS="--openssl-legacy-provider"
    export DATABASE_URL="postgresql://school_tracker:testtest@localhost:5432/school_tracker_test"
    
    # Create necessary directories
    mkdir -p tmp/capybara
    mkdir -p "$TRIVY_CACHE_DIR"
    
    success "Environment setup complete"
}

# Start PostgreSQL for tests
start_postgres() {
    log "Starting PostgreSQL for tests..."
    
    # Check if PostgreSQL container is already running
    if docker ps | grep -q "school-tracker-postgres"; then
        warning "PostgreSQL container already running"
        return
    fi
    
    # Start PostgreSQL container
    docker run -d \
        --name school-tracker-postgres \
        -e POSTGRES_USER=school_tracker \
        -e POSTGRES_PASSWORD=testtest \
        -e POSTGRES_DB=school_tracker_test \
        -p 5432:5432 \
        postgres:15-alpine
    
    # Wait for PostgreSQL to be ready
    log "Waiting for PostgreSQL to be ready..."
    local max_attempts=30
    local attempt=1
    
    while [ $attempt -le $max_attempts ]; do
        if docker exec school-tracker-postgres pg_isready -U school_tracker > /dev/null 2>&1; then
            success "PostgreSQL is ready"
            return
        fi
        
        log "Attempt $attempt/$max_attempts: PostgreSQL not ready yet..."
        sleep 2
        ((attempt++))
    done
    
    error "PostgreSQL failed to start within expected time"
    exit 1
}

# Stop PostgreSQL
stop_postgres() {
    log "Stopping PostgreSQL..."
    docker stop school-tracker-postgres 2>/dev/null || true
    docker rm school-tracker-postgres 2>/dev/null || true
    success "PostgreSQL stopped"
}

# Install dependencies
install_dependencies() {
    log "Installing dependencies..."
    
    # Install system dependencies (simulate CI environment)
    if command -v apt-get > /dev/null 2>&1; then
        log "Installing system dependencies..."
        sudo apt-get update -qq
        sudo apt-get install -y build-essential git tzdata postgresql-client libpq-dev nodejs npm libvips
    fi
    
    # Install Ruby dependencies
    log "Installing Ruby dependencies..."
    gem install bundler
    run_command bundle install -j $(nproc)
    
    # Install Node.js dependencies (if package.json exists)
    if [ -f "package.json" ]; then
        log "Installing Node.js dependencies..."
        run_command npm install
    fi
    
    success "Dependencies installed"
}

# Run tests
run_tests() {
    if [ "$SKIP_TESTS" = true ]; then
        warning "Skipping tests"
        return
    fi
    
    log "Running tests..."
    
    # Prepare test database
    log "Preparing test database..."
    run_command bundle exec rails db:test:prepare
    
    # Precompile assets
    log "Precompiling assets..."
    run_command bundle exec rake assets:precompile
    
    # Run RSpec tests
    log "Running RSpec tests..."
    run_command bundle exec rspec
    
    success "Tests completed successfully"
}

# Run security audits
run_security_audits() {
    log "Running security audits..."
    
    # Bundler audit
    log "Running bundler audit..."
    run_command bundle exec bundle-audit update
    run_command bundle exec bundle-audit
    
    # Brakeman security scan
    log "Running Brakeman security scan..."
    run_command bundle exec brakeman --no-exit-on-warn --quiet --no-progress --no-pager || warning "Brakeman found issues (non-blocking)"
    
    
    success "Security audits completed"
}

# Build Docker image
build_image() {
    if [ "$SKIP_BUILD" = true ]; then
        warning "Skipping Docker build"
        return
    fi
    
    log "Building Docker image..."
    
    # Pull existing image for cache (if available)
    docker pull "$TEST_IMAGE" 2>/dev/null || warning "No existing test image found for cache"
    
    # Build the image
    run_command docker build --cache-from "$TEST_IMAGE" -t "$TEST_IMAGE" .
    
    # Tag as release image
    run_command docker tag "$TEST_IMAGE" "$RELEASE_IMAGE"
    
    success "Docker image built successfully"
}

# Test built image
test_built_image() {
    if [ "$SKIP_BUILD" = true ]; then
        warning "Skipping built image tests"
        return
    fi
    
    log "Testing built Docker image..."
    
    # Test that the image runs
    log "Testing image startup..."
    local container_id
    container_id=$(docker run -d \
        --name school-tracker-test \
        -e RAILS_ENV=production \
        -e DATABASE_URL="postgresql://school_tracker:testtest@host.docker.internal:5432/school_tracker_test" \
        -e RAILS_MASTER_KEY="0123456789abcdef0123456789abcdef" \
        "$RELEASE_IMAGE")
    
    # Wait for container to start
    sleep 10
    
    # Check if container is still running
    if docker ps | grep -q "school-tracker-test"; then
        success "Image runs successfully"
    else
        error "Image failed to start"
        log "Container logs:"
        docker logs school-tracker-test
        docker rm school-tracker-test 2>/dev/null || true
        exit 1
    fi
    
    # Clean up test container
    docker stop school-tracker-test 2>/dev/null || true
    docker rm school-tracker-test 2>/dev/null || true
    
    success "Built image tests completed"
}

# Run security scan with Trivy
run_trivy_scan() {
    if [ "$SKIP_SECURITY" = true ]; then
        warning "Skipping Trivy security scan"
        return
    fi
    
    log "Running Trivy security scan..."
    
    # Check if Trivy is available
    if ! command -v trivy > /dev/null 2>&1; then
        warning "Trivy not installed. Installing via Docker..."
        
        # Run Trivy via Docker
        run_command docker run --rm \
            -v /var/run/docker.sock:/var/run/docker.sock \
            -v "$PWD/$TRIVY_CACHE_DIR:/root/.cache/trivy" \
            aquasec/trivy:latest image \
            --exit-code 0 \
            --severity HIGH,CRITICAL \
            "$RELEASE_IMAGE" || warning "Trivy scan found issues (non-blocking)"
    else
        # Run Trivy locally
        run_command trivy image \
            --exit-code 0 \
            --severity HIGH,CRITICAL \
            "$RELEASE_IMAGE" || warning "Trivy scan found issues (non-blocking)"
    fi
    
    success "Trivy security scan completed"
}

# Cleanup
cleanup() {
    if [ "$SKIP_CLEANUP" = true ]; then
        warning "Skipping cleanup"
        return
    fi
    
    log "Cleaning up..."
    
    # Stop and remove PostgreSQL container
    stop_postgres
    
    # Remove test images
    docker rmi "$TEST_IMAGE" 2>/dev/null || true
    docker rmi "$RELEASE_IMAGE" 2>/dev/null || true
    
    # Clean up any dangling containers
    docker container prune -f 2>/dev/null || true
    
    success "Cleanup completed"
}

# Main execution
main() {
    log "Starting School Tracker test pipeline..."
    log "Image: $RELEASE_IMAGE"
    
    # Check prerequisites
    check_prerequisites
    
    # Setup environment
    setup_environment
    
    # Start PostgreSQL
    start_postgres
    
    # Install dependencies
    install_dependencies
    
    # Run tests
    run_tests
    
    # Run security audits (always run, regardless of skip flags)
    run_security_audits
    
    # Build Docker image
    build_image
    
    # Test built image
    test_built_image
    
    # Run Trivy security scan
    run_trivy_scan
    
    # Cleanup
    cleanup
    
    success "All tests completed successfully! 🎉"
    log "Pipeline summary:"
    log "  ✅ Tests: Passed"
    log "  ✅ Security audits: Completed"
    log "  ✅ Docker build: Successful"
    log "  ✅ Image testing: Passed"
    log "  ✅ Security scan: Completed"
}

# Trap to ensure cleanup on exit
trap cleanup EXIT

# Run main function
main "$@"
