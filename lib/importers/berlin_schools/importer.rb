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
        @test_schools = options[:test_schools] || [
          'Heinrich-Hertz-Gymnasium',
          'Jüdisches Gymnasium Moses Mendelssohn',
          'Max-Planck-Gymnasium',
          'City-Grundschule',
          'GutsMuths-Grundschule'
        ]
        @test_limit = options[:test_limit] || 5
        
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
        @data_processor = DataProcessor.new
      end
      
      def import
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
          
          print "[#{current + 1}/#{total_schools}] Processing: #{school_name}... "
          
          begin
            school_data = @scraper.scrape_school_data(row['link'])
            @data_processor.process_school(school_name, school_data, row)
            puts "✓"
            processed_count += 1
            sleep(0.5) # Rate limiting protection
          rescue => e
            puts "✗ (#{e.message})"
          end
          
          current += 1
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
        puts "Errors: #{stats[:errors].count}"
        
        if stats[:errors].any?
          puts "\nErrors:"
          stats[:errors].each { |error| puts "  #{error}" }
        end
      end
    end
  end
end
