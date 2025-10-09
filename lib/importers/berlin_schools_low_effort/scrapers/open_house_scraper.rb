module Importers
  module BerlinSchoolsLowEffort
    module Scrapers
      class OpenHouseScraper
        def initialize(base_url:, school_type:)
          @base_url = base_url
          @school_type = school_type
          @options = { verbose: true }
        end

        def scrape_and_update
          puts "🏫 Scraping open house dates from #{@base_url}"
          
          # Step 1: Get district links from main open house page
          district_links = extract_district_links
          puts "📋 Found #{district_links.count} district pages"
          
          total_updated = 0
          
          # Step 2: Scrape each district page
          district_links.each_with_index do |district_url, index|
            puts "[#{index + 1}/#{district_links.count}] Processing district: #{district_url}"
            
            begin
              district_data = scrape_district_page(district_url)
              updated_count = update_schools_with_dates(district_data)
              total_updated += updated_count
              puts "  ✓ Updated #{updated_count} schools in this district"
            rescue => e
              puts "  ❌ Error processing district: #{e.message}"
            end
          end
          
          puts "📊 Total schools updated: #{total_updated}"
          total_updated
        end

        private

        def extract_district_links
          main_url = "#{@base_url}/tag-der-offenen-tuer"
          puts "🔍 Fetching main page: #{main_url}"
          
          begin
            require 'open-uri'
            doc = Nokogiri::HTML(URI.open(main_url))
            
            # Look for the first table with district links
            # Based on the DOM structure provided by user
            district_links = []
            
            # Find the table with district links
            table = doc.at_css('table')
            if table
              table.css('tr').each do |row|
                link = row.at_css('a')
                if link && link['href']
                  href = link['href']
                  # Convert relative URLs to absolute
                  if href.start_with?('/')
                    href = "#{@base_url}#{href}"
                  elsif !href.start_with?('http')
                    href = "#{@base_url}/#{href}"
                  end
                  district_links << href
                end
              end
            end
            
            district_links.uniq
          rescue => e
            puts "❌ Error fetching main page: #{e.message}"
            []
          end
        end

        def scrape_district_page(district_url)
          puts "  🔍 Fetching district page: #{district_url}"
          
          begin
            require 'open-uri'
            doc = Nokogiri::HTML(URI.open(district_url))
            school_dates = []
            
            # Look for the table with class "views-table cols-0"
            table = doc.at_css('.views-table.cols-0')
            if table
              table.css('tr').each do |row|
                cell = row.at_css('td')
                next unless cell
                
                # Extract school name (everything before the date span)
                cell_text = cell.text.strip
                date_span = cell.at_css('.date-display-single')
                
                if date_span
                  # Extract school name by removing the date part
                  date_text = date_span.text.strip
                  school_name = cell_text.gsub(date_text, '').strip
                  
                  # Clean up school name (remove address info)
                  # Take only the first line and remove any trailing numbers/addresses
                  school_name = school_name.split("\n").first.strip
                  
                  # Remove common address patterns
                  # Remove everything after the first street name pattern
                  school_name = school_name.gsub(/[A-Za-zäöüßÄÖÜ][a-zäöüß]+\s+\d+.*$/, '').strip
                  school_name = school_name.gsub(/[A-Za-zäöüßÄÖÜ][a-zäöüß]+\s+\d+-\d+.*$/, '').strip
                  school_name = school_name.gsub(/[A-Za-zäöüßÄÖÜ][a-zäöüß]+\s+\d+[A-Za-z].*$/, '').strip
                  
                  if school_name.present?
                    parsed_date = parse_german_date(date_text)
                    
                    if parsed_date
                      school_dates << {
                        name: school_name,
                        date: parsed_date,
                        raw_date: date_text
                      }
                      puts "    📅 #{school_name}: #{parsed_date} (#{date_text})"
                    else
                      puts "    ⚠️  Could not parse date for #{school_name}: #{date_text}"
                    end
                  end
                end
              end
            else
              puts "    ⚠️  No data table found on district page"
            end
            
            school_dates
          rescue => e
            puts "    ❌ Error fetching district page: #{e.message}"
            []
          end
        end

        def parse_german_date(date_string)
          # Parse German date format: "Samstag, 11. Oktober 2025 - 9:00 bis 13:00"
          # Extract just the date part before the time
          date_part = date_string.split(' - ').first
          
          # German month names mapping
          german_months = {
            'Januar' => '01', 'Februar' => '02', 'März' => '03', 'April' => '04',
            'Mai' => '05', 'Juni' => '06', 'Juli' => '07', 'August' => '08',
            'September' => '09', 'Oktober' => '10', 'November' => '11', 'Dezember' => '12'
          }
          
          # Extract day, month, year from "Samstag, 11. Oktober 2025"
          if date_part.match(/(\d{1,2})\.\s+(\w+)\s+(\d{4})/)
            day = $1.rjust(2, '0')
            month_name = $2
            year = $3
            
            month = german_months[month_name]
            if month
              return "#{year}-#{month}-#{day}"
            end
          end
          
          nil
        end

        def update_schools_with_dates(school_dates)
          updated_count = 0
          
          school_dates.each do |school_data|
            school = match_school_by_name(school_data[:name])
            
            if school
              school.update(open_school_date: school_data[:date])
              updated_count += 1
              puts "    ✓ Updated #{school.name}: #{school_data[:date]}"
            else
              puts "    ⚠️  School not found: #{school_data[:name]}"
            end
          end
          
          updated_count
        end

        def match_school_by_name(school_name)
          # Handle school name variations
          # Try exact match first
          school = School.find_by(name: school_name)
          return school if school
          
          # Try variations
          variations = [
            school_name.gsub('Schule', 'Gymnasium'),
            school_name.gsub('Gymnasium', 'Schule'),
            school_name.gsub('Gymnasium', 'Sekundarschule'),
            school_name.gsub('Sekundarschule', 'Gymnasium')
          ]
          
          variations.each do |variation|
            school = School.find_by(name: variation)
            return school if school
          end
          
          # Try partial matches
          if school_name.include?('-')
            base_name = school_name.split('-').first.strip
            school = School.where("name LIKE ?", "#{base_name}%").first
            return school if school
          end
          
          nil
        end
      end
    end
  end
end
