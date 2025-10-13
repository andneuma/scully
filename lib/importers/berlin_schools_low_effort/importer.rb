module Importers
  module BerlinSchoolsLowEffort
    class Importer
      def initialize(options = {})
        @options = options
        @data_processor = DataProcessor.new(update_stats: options[:update_stats] || false)
      end

      def import_all
        puts "🏫 Starting low-effort Berlin schools import..."
        puts "=" * 60
        
        total_schools = 0
        
        # Import federal Sekundarschulen FIRST
        puts "\n📚 Importing Federal Sekundarschulen FIRST..."
        sekundarschule_scraper = Scrapers::FederalSekundarschulenScraper.new(@options)
        sekundarschule_data = sekundarschule_scraper.scrape
        
        if sekundarschule_data.any?
          puts "💾 Processing #{sekundarschule_data.count} federal Sekundarschulen..."
          sekundarschule_data.each do |school_data|
            @data_processor.process_school(school_data)
            total_schools += 1
          end
        end
        
        # Import federal Gemeinschaftsschulen SECOND
        puts "\n📚 Importing Federal Gemeinschaftsschulen SECOND..."
        gemeinschaftsschule_scraper = Scrapers::FederalGemeinschaftsschulenScraper.new(@options)
        gemeinschaftsschule_data = gemeinschaftsschule_scraper.scrape
        
        if gemeinschaftsschule_data.any?
          puts "💾 Processing #{gemeinschaftsschule_data.count} federal Gemeinschaftsschulen..."
          gemeinschaftsschule_data.each do |school_data|
            @data_processor.process_school(school_data)
            total_schools += 1
          end
        end
        
        # Import federal Gymnasium schools THIRD
        puts "\n📚 Importing Federal Gymnasium schools THIRD..."
        gymnasium_scraper = Scrapers::FederalGymnasiumScraper.new(@options)
        gymnasium_data = gymnasium_scraper.scrape
        
        if gymnasium_data.any?
          puts "💾 Processing #{gymnasium_data.count} federal Gymnasium schools..."
          gymnasium_data.each do |school_data|
            @data_processor.process_school(school_data)
            total_schools += 1
          end
        end
        
        # Import private Sekundarschulen FOURTH
        puts "\n📚 Importing Private Sekundarschulen FOURTH..."
        private_sekundarschule_scraper = Scrapers::PrivateSekundarschulenScraper.new(@options)
        private_sekundarschule_data = private_sekundarschule_scraper.scrape
        
        if private_sekundarschule_data.any?
          puts "💾 Processing #{private_sekundarschule_data.count} private Sekundarschulen..."
          private_sekundarschule_data.each do |school_data|
            @data_processor.process_school(school_data)
            total_schools += 1
          end
        end
        
        # Import private Gymnasium schools FIFTH
        puts "\n📚 Importing Private Gymnasium schools FIFTH..."
        private_gymnasium_scraper = Scrapers::PrivateGymnasiumScraper.new(@options)
        private_gymnasium_data = private_gymnasium_scraper.scrape
        
        if private_gymnasium_data.any?
          puts "💾 Processing #{private_gymnasium_data.count} private Gymnasium schools..."
          private_gymnasium_data.each do |school_data|
            @data_processor.process_school(school_data)
            total_schools += 1
          end
        end
        
        # Import private Gemeinschaftsschulen SIXTH
        puts "\n📚 Importing Private Gemeinschaftsschulen SIXTH..."
        private_gemeinschaftsschule_scraper = Scrapers::PrivateGemeinschaftsschulenScraper.new(@options)
        private_gemeinschaftsschule_data = private_gemeinschaftsschule_scraper.scrape
        
        if private_gemeinschaftsschule_data.any?
          puts "💾 Processing #{private_gemeinschaftsschule_data.count} private Gemeinschaftsschulen..."
          private_gemeinschaftsschule_data.each do |school_data|
            @data_processor.process_school(school_data)
            total_schools += 1
          end
        end
        
        puts "\n" + "=" * 60
        puts "🎉 Low-effort import completed!"
        puts "📊 Total schools processed: #{total_schools}"
        puts "=" * 60
      end

      def import_private_sekundarschulen(limit: nil)
        puts "🏫 Starting private Sekundarschulen import..."
        puts "=" * 60
        
        # Initialize the private sekundarschulen scraper
        scraper = Scrapers::PrivateSekundarschulenScraper.new(@options)
        
        # Scrape schools data
        schools_data = scraper.scrape(limit: limit)
        
        if schools_data.any?
          puts "\n💾 Processing #{schools_data.count} private Sekundarschulen schools..."
          stats = @data_processor.process_private_sekundarschulen_data(schools_data)
          
          puts "\n" + "=" * 60
          puts "🎉 Private Sekundarschulen import completed!"
          puts "📊 Total schools processed: #{stats[:processed]}"
          puts "➕ Created: #{stats[:created]}"
          puts "↻ Updated: #{stats[:updated]}"
          puts "⚠️  Skipped: #{stats[:skipped]}"
          puts "❌ Errors: #{stats[:errors]}"
          puts "=" * 60
          
          stats
        else
          puts "⚠️  No private Sekundarschulen schools found to import"
          { processed: 0, created: 0, updated: 0, skipped: 0, errors: 0 }
        end
      end

      def import_private_gymnasium(limit: nil)
        puts "🏫 Starting private Gymnasium import..."
        puts "=" * 60
        
        # Initialize the private gymnasium scraper
        scraper = Scrapers::PrivateGymnasiumScraper.new(@options)
        
        # Scrape schools with optional limit
        schools_data = scraper.scrape(limit: limit)
        
        if schools_data.any?
          puts "\n💾 Processing #{schools_data.count} private Gymnasium schools..."
          stats = { processed: 0, created: 0, updated: 0, skipped: 0, errors: 0 }
          
          schools_data.each do |school_data|
            result = @data_processor.process_school(school_data)
            stats[:processed] += 1
            if result == true
              stats[:created] += 1
            elsif result == false
              stats[:errors] += 1
            end
          end
          
          puts "\n✅ Private Gymnasium processing complete:"
          puts "  📊 Processed: #{stats[:processed]}"
          puts "  ➕ Created: #{stats[:created]}"
          puts "  ↻ Updated: #{stats[:updated]}"
          puts "  ⚠️  Skipped: #{stats[:skipped]}"
          puts "  ❌ Errors: #{stats[:errors]}"
          puts "=" * 60
          
          stats
        else
          puts "⚠️  No private Gymnasium schools found to import"
          { processed: 0, created: 0, updated: 0, skipped: 0, errors: 0 }
        end
      end

      def import_private_gemeinschaftsschulen(limit: nil)
        puts "🏫 Starting private Gemeinschaftsschulen import..."
        puts "=" * 60
        
        # Initialize the private gemeinschaftsschulen scraper
        scraper = Scrapers::PrivateGemeinschaftsschulenScraper.new(@options)
        
        # Scrape schools with optional limit
        schools_data = scraper.scrape(limit: limit)
        
        if schools_data.any?
          puts "\n💾 Processing #{schools_data.count} private Gemeinschaftsschulen schools..."
          stats = { processed: 0, created: 0, updated: 0, skipped: 0, errors: 0 }
          
          schools_data.each do |school_data|
            result = @data_processor.process_school(school_data)
            stats[:processed] += 1
            if result == true
              stats[:created] += 1
            elsif result == false
              stats[:errors] += 1
            end
          end
          
          puts "\n✅ Private Gemeinschaftsschulen processing complete:"
          puts "  📊 Processed: #{stats[:processed]}"
          puts "  ➕ Created: #{stats[:created]}"
          puts "  ↻ Updated: #{stats[:updated]}"
          puts "  ⚠️  Skipped: #{stats[:skipped]}"
          puts "  ❌ Errors: #{stats[:errors]}"
          puts "=" * 60
          
          stats
        else
          puts "⚠️  No private Gemeinschaftsschulen schools found to import"
          { processed: 0, created: 0, updated: 0, skipped: 0, errors: 0 }
        end
      end
    end
  end
end
