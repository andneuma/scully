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
        
        # Import federal Gemeinschaftsschulen FIRST
        puts "\n📚 Importing Federal Gemeinschaftsschulen FIRST..."
        gemeinschaftsschule_scraper = Scrapers::FederalGemeinschaftsschulenScraper.new(@options)
        gemeinschaftsschule_data = gemeinschaftsschule_scraper.scrape
        
        if gemeinschaftsschule_data.any?
          puts "💾 Processing #{gemeinschaftsschule_data.count} federal Gemeinschaftsschulen..."
          gemeinschaftsschule_data.each do |school_data|
            @data_processor.process_school(school_data)
            total_schools += 1
          end
        end
        
        # Import federal Sekundarschulen SECOND
        puts "\n📚 Importing Federal Sekundarschulen SECOND..."
        sekundarschule_scraper = Scrapers::FederalSekundarschulenScraper.new(@options)
        sekundarschule_data = sekundarschule_scraper.scrape
        
        if sekundarschule_data.any?
          puts "💾 Processing #{sekundarschule_data.count} federal Sekundarschulen..."
          sekundarschule_data.each do |school_data|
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
        
        puts "\n" + "=" * 60
        puts "🎉 Low-effort import completed!"
        puts "📊 Total schools processed: #{total_schools}"
        puts "=" * 60
      end
    end
  end
end
