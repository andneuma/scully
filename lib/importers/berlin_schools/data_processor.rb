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
        
        # Handle school type
        school_type = find_or_create_school_type(data[:school_type_data])
        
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
          students_count: data[:students_count],
          school_type: school_type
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
      
      def find_or_create_school_type(school_type_data)
        return nil if school_type_data.blank?
        
        # Find existing school type by name
        school_type = SchoolType.find_by(name: school_type_data[:name])
        
        if school_type
          # Update federal status if it has changed
          if school_type.federal != school_type_data[:federal]
            school_type.update!(federal: school_type_data[:federal])
            puts "Updated school type '#{school_type.name}' federal status to #{school_type_data[:federal]}"
          end
        else
          # Create new school type
          school_type = SchoolType.create!(
            name: school_type_data[:name],
            text: "Imported from berlin.de",
            federal: school_type_data[:federal]
          )
          puts "Created new school type: '#{school_type.name}' (federal: #{school_type.federal})"
        end
        
        school_type
      end
    end
  end
end
