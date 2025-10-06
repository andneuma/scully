require 'csv'
require_relative 'fallback_scraper'
require_relative 'data_processor'

# Conditionally require CapybaraScraper
begin
  require_relative 'capybara_scraper'
rescue LoadError
  # Capybara not available, will use HTTP scraper only
end

module Importers
  module BerlinSchools
    class Importer
      def initialize(options = {})
        @csv_path = Rails.root.join('supplementary', 'berlin_schools.csv')
        @use_capybara = options[:use_capybara] || false
        @test_mode = options[:test_mode] || false
        @random_mode = options[:random_mode] || false
        @random_count = options[:random_count] || 5
        @skip_existing = options.fetch(:skip_existing, true) # Default to true
        @update_stats = options[:update_stats] || false # Default to false
        @test_schools = options[:test_schools] || [
          'Heinrich-Hertz-Gymnasium',
          'Jüdisches Gymnasium Moses Mendelssohn',
          'Max-Planck-Gymnasium',
          'City-Grundschule',
          'GutsMuths-Grundschule'
        ]
        @test_limit = options[:test_limit] || 5
        @skipped_count = 0
        
        if @use_capybara
          if defined?(CapybaraScraper)
            @scraper = CapybaraScraper.new
          else
            puts "Capybara not available, falling back to HTTP scraper"
            @scraper = FallbackScraper.new
          end
        else
          @scraper = FallbackScraper.new
        end
        @data_processor = DataProcessor.new(update_stats: @update_stats)
      end
      
      def import
        # For random mode, we need to read all rows into memory first
        if @random_mode
          all_rows = []
          CSV.foreach(@csv_path, headers: true, col_sep: ';') do |row|
            all_rows << row
          end
          total_schools = all_rows.count
          
          selected_rows = all_rows.sample(@random_count)
          puts "Starting Berlin schools import (#{@random_count} random schools from #{total_schools})..."
          puts "Mode: #{@use_capybara ? 'Capybara (browser)' : 'HTTP (fast)'}"
          puts "=" * 50
          puts "Selected schools:"
          selected_rows.each { |row| puts "  - #{row['name_of_school']}" }
          puts "=" * 50
          
          selected_rows.each_with_index do |row, index|
            school_name = row['name_of_school']
            
            # Skip if school already exists and skip_existing flag is true
            if @skip_existing && School.exists?(name: school_name)
              puts "[#{index + 1}/#{@random_count}] Skipping: #{school_name} (already exists) ⊘"
              @skipped_count += 1
              next
            end
            
            print "[#{index + 1}/#{@random_count}] Processing: #{school_name}... "
            
            begin
              school_data = @scraper.scrape_school_data(row['link'])
              result = @data_processor.process_school(school_name, school_data, row)
              if result == :skipped
                # Already logged by SchoolTypeMapper
              else
                puts "✓"
              end
              sleep(0.5) # Rate limiting protection
            rescue => e
              puts "✗ (#{e.message})"
            end
          end
        else
          # Original logic for test_mode and normal import
          total_schools = CSV.read(@csv_path, headers: true, col_sep: ';').count
          puts "Starting Berlin schools import (#{total_schools} schools)..."
          puts "Mode: #{@use_capybara ? 'Capybara (browser)' : 'HTTP (fast)'}"
          puts "=" * 50
          
          current = 0
          processed_count = 0
          CSV.foreach(@csv_path, headers: true, col_sep: ';') do |row|
            school_name = row['name_of_school']
            
            # In test mode, only process the specified schools up to the limit
            if @test_mode
              next unless @test_schools.include?(school_name)
              break if processed_count >= @test_limit
            end
            
            # Skip if school already exists and skip_existing flag is true
            if @skip_existing && School.exists?(name: school_name)
              puts "[#{current + 1}/#{total_schools}] Skipping: #{school_name} (already exists) ⊘"
              @skipped_count += 1
              current += 1
              next
            end
            
            print "[#{current + 1}/#{total_schools}] Processing: #{school_name}... "
            
            begin
              school_data = @scraper.scrape_school_data(row['link'])
              result = @data_processor.process_school(school_name, school_data, row)
              if result == :skipped
                # Already logged by SchoolTypeMapper
              else
                puts "✓"
                processed_count += 1
              end
              sleep(0.5) # Rate limiting protection
            rescue => e
              puts "✗ (#{e.message})"
            end
            
            current += 1
          end
        end
        
        print_summary
      end
      
      private
      
      def print_summary
        stats = @data_processor.stats
        puts "\n" + "=" * 50
        puts "Import Summary:"
        puts "Created: #{stats[:created]}"
        puts "Updated: #{stats[:updated]}"
        puts "Skipped (existing): #{@skipped_count}"
        puts "Skipped (school type): #{stats[:skipped_school_types]}"
        puts "Errors: #{stats[:errors].count}"
        
        if stats[:errors].any?
          puts "\nErrors:"
          stats[:errors].each { |error| puts "  #{error}" }
        end
      end
    end
  end
end
