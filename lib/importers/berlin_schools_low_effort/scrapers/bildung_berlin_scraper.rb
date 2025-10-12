module Importers
  module BerlinSchoolsLowEffort
    module Scrapers
      class BildungBerlinScraper
        begin
          require 'capybara'
          require 'capybara/dsl'
          include Capybara::DSL
        rescue LoadError
          puts "Capybara not available. Please run: bundle install"
          raise
        end
        
        def initialize
          Capybara.default_driver = :selenium_chrome_headless
          Capybara.app_host = 'https://www.bildung.berlin.de'
        end
        
        def scrape_by_school_id(berlin_school_id)
          return {} if berlin_school_id.blank?
          
          puts "  🔍 Fetching data from Bildung Berlin for school ID: #{berlin_school_id}"
          
          visit('/Schulverzeichnis/')
          fill_in('txtSuchbegriff', with: berlin_school_id)
          
          # Find and click search button - try different possible button names
          begin
            click_button('btnSuchen')
          rescue
            begin
              click_button('Suchen')
            rescue
              # Try to find any submit button or form submission
              find('input[type="submit"]').click
            end
          end
          
          # Wait for results - look for the school portrait page
          begin
            find('#divAllgemein', wait: 10)
            puts "  ✅ Found school portrait page"
          rescue
            puts "  ⚠️  School portrait page not found for ID: #{berlin_school_id}"
            return {}
          end
          
          extract_contact_data
        rescue => e
          puts "  ❌ Bildung Berlin scraping failed for ID #{berlin_school_id}: #{e.message}"
          {}
        end
        
        private
        
        def extract_contact_data
          {
            telephone: safe_extract('#ContentPlaceHolderMenuListe_lblTelefon'),
            fax: safe_extract('#ContentPlaceHolderMenuListe_lblFax'),
            email: safe_extract_href('#ContentPlaceHolderMenuListe_HLinkEMail', 'mailto:'),
            school_website: safe_extract_href('#ContentPlaceHolderMenuListe_HLinkWeb')
          }
        end
        
        def safe_extract(selector)
          find(selector).text.strip
        rescue
          nil
        end
        
        def safe_extract_href(selector, prefix_to_remove = nil)
          href = find(selector)['href']
          href = href.gsub(prefix_to_remove, '') if prefix_to_remove
          href = href.gsub(/\s+/, '') # Remove any whitespace/encoding issues
          href = href.gsub(/\t/, '') # Remove tab characters
          href = href.gsub(/%09/, '') # Remove URL-encoded tab characters
          href.strip
        rescue
          nil
        end
      end
    end
  end
end
