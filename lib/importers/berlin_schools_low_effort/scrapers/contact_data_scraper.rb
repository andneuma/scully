module Importers
  module BerlinSchoolsLowEffort
    module Scrapers
      class ContactDataScraper
        CONTACT_DATA_URL = 'https://www.bildungsstatistik.berlin.de/statistik/ListGen/schuldaten_a.aspx'
        
        def initialize
          @contact_data = fetch_contact_data
        end
        
        # Interface method to get contact information for a school
        # @param school_name [String] The name of the school to search for
        # @param attributes [Array<Symbol>] The attributes to retrieve (e.g., [:phone, :email])
        # @return [Hash] Hash with requested attributes or empty hash if not found
        def get_contact_info(school_name, attributes = [:phone, :email])
          return {} if @contact_data.empty?
          
               # Find matching school record
               school_record = find_school_record(school_name)
               unless school_record
                 puts "    📞 No contact data found for: #{school_name}"
                 return {}
               end
               
               # Check if the match was unambiguous
               matching_schools = find_all_matching_schools(school_name)
               if matching_schools.count > 1
                 puts "    📞 Ambiguous match for #{school_name} (#{matching_schools.count} matches) - using first match"
                 # Return empty hash to indicate we should use fallback
                 return {}
               end
               
               # Extract requested attributes
               result = {}
               attributes.each do |attr|
                 result[attr] = school_record[attr] if school_record[attr]
               end
               
               puts "    📞 Contact data for #{school_name}: #{result.inspect}"
               result
        end
        
        private
        
        def fetch_contact_data
          require 'nokogiri'
          require 'open-uri'
          require 'openssl'
          
          puts "📞 Fetching contact data from Berlin education statistics..."
          
          begin
            # Open with SSL verification disabled for the Berlin education statistics site
            doc = Nokogiri::HTML(URI.open(CONTACT_DATA_URL, ssl_verify_mode: OpenSSL::SSL::VERIFY_NONE))
            contact_records = []
            
            # Parse the table rows
            doc.css('tbody tr').each do |row|
              cells = row.css('td')
              next if cells.count < 8 # Skip header and incomplete rows
              
              # Extract data from table cells
              record = {
                bsn: cells[0].text.strip,
                name: cells[1].text.strip,
                postal_code: cells[2].text.strip,
                address: cells[3].text.strip,
                phone: cells[4].text.strip,
                fax: cells[5].text.strip,
                email: cells[6].text.strip,
                website: cells[7].text.strip
              }
              
              # Only add records with valid data
              if record[:name].present? && record[:name] != 'Name'
                contact_records << record
              end
            end
            
            puts "📞 Found #{contact_records.count} contact records"
            contact_records
            
          rescue => e
            puts "⚠️  Error fetching contact data: #{e.message}"
            []
          end
        end
        
        def find_school_record(school_name)
          return nil if school_name.blank?
          
          # Try exact match first
          exact_match = @contact_data.find { |record| 
            record[:name].downcase == school_name.downcase 
          }
          return exact_match if exact_match
          
          # Try partial match (school name contains or is contained in record name)
          partial_match = @contact_data.find { |record|
            record_name = record[:name].downcase
            search_name = school_name.downcase
            
            # Remove common suffixes for better matching
            clean_record_name = record_name.gsub(/\s+(gymnasium|schule|oberschule|grundschule)$/, '')
            clean_search_name = search_name.gsub(/\s+(gymnasium|schule|oberschule|grundschule)$/, '')
            
            clean_record_name.include?(clean_search_name) || 
            clean_search_name.include?(clean_record_name)
          }
          
          partial_match
        end

        def find_all_matching_schools(school_name)
          return [] if school_name.blank?
          
          # Try exact match first
          exact_matches = @contact_data.select { |record| 
            record[:name].downcase == school_name.downcase 
          }
          return exact_matches if exact_matches.any?
          
          # Try partial match (school name contains or is contained in record name)
          @contact_data.select { |record|
            record_name = record[:name].downcase
            search_name = school_name.downcase
            
            # Remove common suffixes for better matching
            clean_record_name = record_name.gsub(/\s+(gymnasium|schule|oberschule|grundschule)$/, '')
            clean_search_name = search_name.gsub(/\s+(gymnasium|schule|oberschule|grundschule)$/, '')
            
            clean_record_name.include?(clean_search_name) || 
            clean_search_name.include?(clean_record_name)
          }
        end
      end
    end
  end
end
