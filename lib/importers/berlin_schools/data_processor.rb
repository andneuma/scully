module Importers
  module BerlinSchools
    class DataProcessor
      def initialize
        @schools_created = 0
        @schools_updated = 0
        @errors = []
      end
      
      def process_school(name, data, csv_row)
        school = School.find_or_initialize_by(name: name)
        
        # Parse address components
        address_parts = parse_address(data[:city])
        
        # Build full address for geocoding
        full_address = "#{data[:street]}, #{address_parts[:postal_code]} #{address_parts[:city]}, Deutschland"
        
        school.assign_attributes(
          telephone: data[:telephone],
          email: data[:email],
          website: data[:website] || 'https://example.com', # Fallback for required field
          street: data[:street],
          postal_code: address_parts[:postal_code],
          city: address_parts[:city],
          district: address_parts[:district],
          country: 'Deutschland',
          address: full_address, # This will trigger geocoding
          information: data[:information],
          students_stats: data[:students_stats],
          students_count: data[:students_count]
        )
        
        if school.new_record?
          school.save!(validate: false) # Skip validations for import
          @schools_created += 1
        else
          school.save!(validate: false)
          @schools_updated += 1
        end
        
        school
      rescue => e
        @errors << "#{name}: #{e.message}"
        raise e
      end
      
      def stats
        {
          created: @schools_created,
          updated: @schools_updated,
          errors: @errors
        }
      end
      
      private
      
      def parse_address(city_string)
        # Parse "10247 Berlin (Friedrichshain)" format
        if city_string&.match(/(\d{5})\s+Berlin\s+\(([^)]+)\)/)
          {
            postal_code: $1,
            city: 'Berlin',
            district: $2
          }
        else
          {
            postal_code: nil,
            city: city_string,
            district: nil
          }
        end
      end
      
      def parse_school_type(school_type_string)
        return [] if school_type_string.blank?
        
        school_type_string.split(',').map(&:strip)
      end
    end
  end
end
