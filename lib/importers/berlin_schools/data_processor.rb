# School type mapping is now handled by SchoolType model

module Importers
  module BerlinSchools
    class DataProcessor
      def initialize(update_stats: false)
        @schools_created = 0
        @schools_updated = 0
        @errors = []
        @skipped_school_types = 0
        @update_stats = update_stats
      end
      
      def process_school(name, data, csv_row)
        # Check if school type should be imported
        if data[:school_type_data].present?
          scraped_type = data[:school_type_data][:name]
          unless SchoolType.should_import?(scraped_type)
            @skipped_school_types += 1
            return :skipped
          end
        end
        
        # Extract Berlin Schulverzeichnis ID from CSV link
        berlin_id = csv_row['link'].match(/IDSchulzweig=(\d+)/)&.[](1)
        
        # Extract specialization from school name (content in brackets)
        specialization = extract_specialization(name)
        
        # Use Berlin ID as primary identifier, fallback to name + specialization
        if berlin_id.present?
          school = School.find_or_initialize_by(berlin_schulverzeichnis_id: berlin_id)
          # If school exists but has different name, update it
          if school.persisted? && school.name != name
            Rails.logger.info "Updating school name: #{school.name} -> #{name} (Berlin ID: #{berlin_id})"
          end
        else
          # Fallback to name + specialization lookup if no Berlin ID
          school = School.find_or_initialize_by(name: name, specialization: specialization)
          Rails.logger.warn "No Berlin ID found for school: #{name} (#{csv_row['link']})"
        end
        
        # Parse address components
        address_parts = parse_address(data[:city])
        
        # Build full address for geocoding
        full_address = "#{data[:street]}, #{address_parts[:postal_code]} #{address_parts[:city]}, Deutschland"
        
        # Handle school type (with mapping)
        school_type = find_or_create_school_type(data[:school_type_data])
        
        # Base attributes (always updated)
        base_attributes = {
          name: data[:name] || name, # Use scraped name if available, fallback to CSV name
          berlin_schulverzeichnis_id: berlin_id, # Set Berlin ID
          specialization: specialization, # Set specialization
          telephone: data[:telephone],
          email: data[:email],
          school_website: data[:school_website] || 'https://example.com', # Fallback for required field
          street: data[:street],
          postal_code: address_parts[:postal_code],
          city: address_parts[:city],
          district: address_parts[:district],
          country: 'Deutschland',
          address: full_address, # This will trigger geocoding
          information: data[:information],
          school_type: school_type,
          federal: data[:school_type_data]&.dig(:federal) || false
        }
        
        # Stats attributes (only updated if update_stats is true or school is new)
        stats_attributes = {
          students_count: data[:students_count],
          students_stats_data: data[:students_stats_data],
          teachers_count: data[:teachers_count],
          teachers_stats_data: data[:teachers_stats_data]
        }
        
        # Combine attributes based on update_stats flag
        if @update_stats || school.new_record?
          school.assign_attributes(base_attributes.merge(stats_attributes))
        else
          school.assign_attributes(base_attributes)
        end
        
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
          skipped_school_types: @skipped_school_types,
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
        
        # Map the scraped school type to consolidated type
        scraped_type = school_type_data[:name]
        consolidated_type = SchoolType.map_school_type(scraped_type)
        
        return nil if consolidated_type.nil?
        
        # Find existing school type by consolidated name
        school_type = SchoolType.find_by(name: consolidated_type)
        
        if school_type
          if scraped_type != consolidated_type
            puts "Mapping '#{scraped_type}' → '#{consolidated_type}'"
          else
            puts "Using existing school type: '#{school_type.name}'"
          end
        else
          # Create new school type with consolidated name
          school_type = SchoolType.create!(
            name: consolidated_type,
            text: "Imported from berlin.de"
          )
          puts "Created new school type: '#{consolidated_type}'"
        end
        
        school_type
      end
      
      def extract_specialization(school_name)
        # Extract content from brackets in school name
        # Examples: "Förderschule (Geistige Entwicklung)" -> "Geistige Entwicklung"
        #          "Grundschule (öffentlich)" -> "öffentlich"
        #          "Schule am Beispiel" -> nil
        if match = school_name.match(/\(([^)]+)\)/)
          match[1].strip
        else
          nil
        end
      end
    end
  end
end
