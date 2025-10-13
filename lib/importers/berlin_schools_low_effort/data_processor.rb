# Low-effort data processor for Berlin schools
# Handles different data sources and parsing approaches
module Importers
  module BerlinSchoolsLowEffort
    class DataProcessor
      attr_reader :update_stats, :stats
      
      def initialize(update_stats: false)
        @update_stats = update_stats
        @stats = {
          processed: 0,
          created: 0,
          updated: 0,
          skipped: 0,
          errors: 0
        }
      end
      
      def process_private_sekundarschulen_data(schools_data)
        puts "🏫 Processing #{schools_data.count} private Sekundarschulen schools..."
        
        schools_data.each do |school_data|
          process_school(school_data)
        end
        
        puts "✅ Private Sekundarschulen processing complete:"
        puts "  📊 Processed: #{@stats[:processed]}"
        puts "  ➕ Created: #{@stats[:created]}"
        puts "  ↻ Updated: #{@stats[:updated]}"
        puts "  ⚠️  Skipped: #{@stats[:skipped]}"
        puts "  ❌ Errors: #{@stats[:errors]}"
        
        @stats
      end

      def process_school(school_data)
        @stats[:processed] += 1
        start_time = Time.current
        
        begin
          # Find or create school by name and school_base_data_website
          school = School.find_or_initialize_by(
            name: school_data[:name],
            school_base_data_website: school_data[:school_base_data_website]
          )
          
          
          # Map school type using SchoolType mapping
          mapped_type = SchoolType.map_school_type(school_data[:school_type])
          if mapped_type
            school_type = SchoolType.find_by(name: mapped_type)
          else
            # If mapping returns nil, try to find the school type directly
            # This handles cases where the scraper already returns mapped types
            school_type = SchoolType.find_by(name: school_data[:school_type])
          end
          
          # Add school type to school if found and not already associated
          if school_type && !school.school_types.include?(school_type)
            school.school_types << school_type
            puts "  ✓ Added school type: #{school_type.name}"
          elsif school_type && school.school_types.include?(school_type)
            puts "  → School type already associated: #{school_type.name}"
          else
            puts "  ⚠️  School type not found: #{school_data[:school_type]}"
          end
          
          # Handle degree associations for schools that can offer degrees
          if school_type&.name == 'Integrierte Sekundarschule (ISS)'
            assign_iss_degrees(school, school_data)
          elsif school_type&.name == 'Gemeinschaftsschule'
            assign_gemeinschaftsschule_degrees(school, school_data)
          elsif school_type&.name == 'Gymnasium'
            assign_gymnasium_degrees(school, school_data)
          end
          
          # Update school attributes - only assign if they have values
          attributes_to_update = {}
          
          # Basic attributes - only update if different
          # Skip address updates if school already has coordinates (no need to geocode again)
          if school_data[:address].present? && (school.latitude.blank? || school.longitude.blank?)
            attributes_to_update[:address] = school_data[:address]
          elsif school_data[:address].present? && school.address != school_data[:address]
            attributes_to_update[:address] = school_data[:address]
          end
          # Only update fields if they're different
          attributes_to_update[:district] = school_data[:district] if school_data[:district].present? && school.district != school_data[:district]
          attributes_to_update[:city] = school_data[:city] if school_data[:city].present? && school.city != school_data[:city]
          attributes_to_update[:students_count] = school_data[:students_count] if school_data[:students_count].present? && school.students_count != school_data[:students_count]
          attributes_to_update[:teachers_count] = school_data[:teachers_count] if school_data[:teachers_count].present? && school.teachers_count != school_data[:teachers_count]
          attributes_to_update[:school_website] = school_data[:school_website] if school_data[:school_website].present? && school.school_website != school_data[:school_website]
          attributes_to_update[:federal] = school_data[:federal] if school_data[:federal] != nil && school.federal != school_data[:federal]
          attributes_to_update[:information] = school_data[:information] if school_data[:information].present? && school.information.to_plain_text != school_data[:information]
          attributes_to_update[:berlin_school_id] = school_data[:berlin_school_id] if school_data[:berlin_school_id].present? && school.berlin_school_id != school_data[:berlin_school_id]
          
          # Skip specialization for now - focus on base data
          
          # Contact information - only update if different
          attributes_to_update[:email] = school_data[:email] if school_data[:email].present? && school.email != school_data[:email]
          attributes_to_update[:telephone] = school_data[:phone] if school_data[:phone].present? && school.telephone != school_data[:phone]
          
          # Fallback: Try to fetch missing data from Bildung Berlin
          if should_fetch_from_bildung_berlin?(school_data)
            bildung_data = fetch_from_bildung_berlin(school_data[:berlin_school_id])
            school_data = merge_bildung_data(school_data, bildung_data)
            
            # Update attributes with fetched data if original fields were blank
            attributes_to_update[:email] = school_data[:email] if school_data[:email].present? && school.email != school_data[:email]
            attributes_to_update[:telephone] = school_data[:phone] if school_data[:phone].present? && school.telephone != school_data[:phone]
            attributes_to_update[:school_website] = school_data[:school_website] if school_data[:school_website].present? && school.school_website != school_data[:school_website]
            attributes_to_update[:students_count] = school_data[:students_count] if school_data[:students_count].present? && school.students_count != school_data[:students_count]
            attributes_to_update[:teachers_count] = school_data[:teachers_count] if school_data[:teachers_count].present? && school.teachers_count != school_data[:teachers_count]
            attributes_to_update[:students_stats_data] = school_data[:students_stats_data] if school_data[:students_stats_data].present? && school.students_stats_data != school_data[:students_stats_data]
            attributes_to_update[:teachers_stats_data] = school_data[:teachers_stats_data] if school_data[:teachers_stats_data].present? && school.teachers_stats_data != school_data[:teachers_stats_data]
          end
          
          # Only assign attributes that have values
          school.assign_attributes(attributes_to_update) if attributes_to_update.any?
          
          # Save the school
          if school.save
            processing_time = Time.current - start_time
            if school.previously_new_record?
              @stats[:created] += 1
              puts "  ✓ Created: #{school.name} (#{processing_time.round(3)}s)"
            else
              @stats[:updated] += 1
              puts "  ↻ Updated: #{school.name} (#{processing_time.round(3)}s)"
            end
            return true
          else
            @stats[:errors] += 1
            puts "  ❌ Failed to save #{school.name}: #{school.errors.full_messages.join(', ')}"
            return false
          end
          
        rescue => e
          @stats[:errors] += 1
          puts "  ❌ Error processing #{school_data[:name]}: #{e.message}"
          return false
        end
      end
      
      private
      
      def find_school_type(type_name)
        return nil if type_name.blank?
        
        # Try to find existing school type
        school_type = SchoolType.find_by('LOWER(name) = ?', type_name.downcase)
        
        # If not found, create it
        if school_type.nil?
          school_type = SchoolType.create!(
            name: type_name,
            text: "Imported from berlin.de"
          )
          puts "Created new school type: '#{school_type.name}'"
        end
        
        school_type
      end

      def assign_iss_degrees(school, school_data)
        # Get the original school type name from the scraper
        original_type = school_data[:school_type]
        
        # Determine degrees based on original type
        degrees_to_assign = []
        
        if original_type&.include?('ohne gymnasialer Oberstufe')
          # ISS ohne Oberstufe: MSA, EBBR, BBR (no Abitur)
          degrees_to_assign = ['MSA', 'EBBR', 'BBR']
        elsif original_type&.include?('mit gymnasialer Oberstufe')
          # ISS mit Oberstufe: Abitur, MSA, EBBR, BBR
          degrees_to_assign = ['Abitur', 'MSA', 'EBBR', 'BBR']
        else
          # Default ISS: assume mit Oberstufe (all degrees)
          degrees_to_assign = ['Abitur', 'MSA', 'EBBR', 'BBR']
        end
        
        # Clear existing degrees and assign new ones
        school.degrees.clear
        degrees_to_assign.each do |abbreviation|
          degree = Degree.find_by(abbreviation: abbreviation)
          if degree
            school.degrees << degree
          else
            puts "  ⚠️  Degree not found: #{abbreviation}"
          end
        end
        
        # Degrees are now assigned, has_abitur? method will query them
      end

      def assign_gemeinschaftsschule_degrees(school, school_data)
        # Get the original school type name from the scraper
        original_type = school_data[:school_type]
        
        # Determine degrees based on original type
        degrees_to_assign = []
        
        if original_type&.include?('ohne gymnasialer Oberstufe')
          # Gemeinschaftsschule ohne Oberstufe: MSA, EBBR, BBR (no Abitur)
          degrees_to_assign = ['MSA', 'EBBR', 'BBR']
        elsif original_type&.include?('mit gymnasialer Oberstufe')
          # Gemeinschaftsschule mit Oberstufe: Abitur, MSA, EBBR, BBR
          degrees_to_assign = ['Abitur', 'MSA', 'EBBR', 'BBR']
        else
          # Default Gemeinschaftsschule: assume mit Oberstufe (all degrees)
          degrees_to_assign = ['Abitur', 'MSA', 'EBBR', 'BBR']
        end
        
        # Clear existing degrees and assign new ones
        school.degrees.clear
        degrees_to_assign.each do |abbreviation|
          degree = Degree.find_by(abbreviation: abbreviation)
          if degree
            school.degrees << degree
          else
            puts "  ⚠️  Degree not found: #{abbreviation}"
          end
        end
      end

      def assign_gymnasium_degrees(school, school_data)
        # Gymnasien can offer all degrees: BBR, EBBR, MSA, Abitur
        # According to Berlin education system
        degrees_to_assign = ['Abitur', 'MSA', 'EBBR', 'BBR']
        
        # Clear existing degrees and assign new ones
        school.degrees.clear
        degrees_to_assign.each do |abbreviation|
          degree = Degree.find_by(abbreviation: abbreviation)
          if degree
            school.degrees << degree
          else
            puts "  ⚠️  Degree not found: #{abbreviation}"
          end
        end
      end

      def build_specialization(school_data)
        parts = []
        
        # Add school number if present
        parts << "Schulnummer: #{school_data[:school_number]}" if school_data[:school_number]
        
        # Add languages if present
        parts << "Sprachen: #{school_data[:languages]}" if school_data[:languages]
        
        # Add subjects if present
        parts << "Leistungskurse: #{school_data[:subjects]}" if school_data[:subjects]
        
        # Add special features
        features = []
        features << "Klasse 5 verfügbar" if school_data[:grade_5_available]
        features << "Schnelllernerklassen" if school_data[:schnelllernerklassen]
        
        parts << "Besonderheiten: #{features.join(', ')}" if features.any?
        
        parts.join(' | ')
      end

      def should_fetch_from_bildung_berlin?(school_data)
        school_data[:berlin_school_id].present? &&
        (school_data[:email].blank? || school_data[:phone].blank? || 
         school_data[:students_count].blank? || school_data[:teachers_count].blank? ||
         school_data[:students_stats_data].blank? || school_data[:teachers_stats_data].blank?)
      end

      def fetch_from_bildung_berlin(berlin_school_id)
        scraper = Scrapers::BildungBerlinScraper.new
        scraper.scrape_by_school_id(berlin_school_id)
      rescue => e
        puts "  ⚠️  Bildung Berlin fallback failed: #{e.message}"
        {}
      end

      def merge_bildung_data(school_data, bildung_data)
        # Only use bildung_data if original field is blank
        school_data[:email] ||= bildung_data[:email]
        school_data[:phone] ||= bildung_data[:telephone]
        school_data[:school_website] ||= bildung_data[:school_website]
        school_data[:students_count] = bildung_data[:students_count] if school_data[:students_count].blank? && bildung_data[:students_count].present?
        school_data[:teachers_count] = bildung_data[:teachers_count] if school_data[:teachers_count].blank? && bildung_data[:teachers_count].present?
        school_data[:students_stats_data] = bildung_data[:students_stats_data] if school_data[:students_stats_data].blank? && bildung_data[:students_stats_data].present?
        school_data[:teachers_stats_data] = bildung_data[:teachers_stats_data] if school_data[:teachers_stats_data].blank? && bildung_data[:teachers_stats_data].present?
        school_data
      end
    end
  end
end
