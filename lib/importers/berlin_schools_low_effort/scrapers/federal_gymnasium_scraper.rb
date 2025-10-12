module Importers
  module BerlinSchoolsLowEffort
    module Scrapers
      class FederalGymnasiumScraper
        BASE_URL = 'https://www.gymnasium-berlin.net/schulliste'
        
        def initialize(options = {})
          @options = options
          @contact_scraper = ContactDataScraper.new
        end

        def scrape
          puts "🏫 Scraping Federal Gymnasium schools from #{BASE_URL}"
          
          # Step 1: Get list of schools with their detail page URLs
          school_links = extract_school_links
          puts "📋 Found #{school_links.count} federal Gymnasium schools"
          
          # Step 2: Scrape detail pages for each school
          schools_data = []
          school_links.each_with_index do |school_link, index|
            puts "  [#{index + 1}/#{school_links.count}] Processing: #{school_link[:name]}..."
            
            begin
              school_data = scrape_school_detail(school_link)
              if school_data
                schools_data << school_data
                puts "    ✓ Successfully scraped: #{school_data[:name]}"
              else
                puts "    ⚠️  No data found for: #{school_link[:name]}"
              end
            rescue => e
              puts "    ❌ Error scraping #{school_link[:name]}: #{e.message}"
            end
          end
          
          puts "✅ Successfully scraped #{schools_data.count} federal Gymnasium schools"
          schools_data
        end

        private

        def extract_school_links
          require 'nokogiri'
          require 'open-uri'
          
          school_links = []
          
          # Get the school list page
          doc = Nokogiri::HTML(URI.open(BASE_URL))
          
          # Extract school links from the alphabetical list
          doc.css('a').each do |link|
            href = link['href']
            text = link.text.strip
            
            # Check if this looks like a school link
            if href&.match?(/^\/[a-z0-9-]+$/) && 
               text.match?(/Gymnasium|Schule|Schulfarm/i) && 
               !text.match?(/Navigation|Karte|Statistik|Links|Berufliche|Volkshochschul|Zum Seitenanfang|Markt der Oberschulen|Sekundarschulen|Privatgymnasien|Home|Gymnasien|Direkt|Inhalt/i) &&
               text.length > 10 # Must be a reasonable school name length
              
              school_name = text
              detail_url = "https://www.gymnasium-berlin.net" + href
              
              # Avoid duplicates
              next if school_links.any? { |existing| existing[:name] == school_name }
              
              school_links << {
                name: school_name,
                detail_url: detail_url,
                federal: true,
                school_type: 'Gymnasium'
              }
            end
          end
          
          puts "Found #{school_links.count} total school links"
          school_links
        end

        def scrape_school_detail(link_data)
          require 'nokogiri'
          require 'open-uri'
          
          doc = Nokogiri::HTML(URI.open(link_data[:detail_url]))
          
          school_data = {
            name: extract_school_name(doc) || link_data[:name],
            address: extract_address(doc),
            district: extract_district(doc),
            city: extract_city(doc),
            school_number: extract_school_number(doc),
            students_count: extract_students_count(doc),
            teachers_count: extract_teachers_count(doc),
            school_website: extract_school_website(doc),
            languages: extract_languages(doc),
            subjects: extract_subjects(doc),
            grade_5_available: extract_grade_5_availability(doc),
            schnelllernerklassen: extract_schnelllernerklassen(doc),
            federal: link_data[:federal],
            school_type: link_data[:school_type],
            school_base_data_website: link_data[:detail_url],
            berlin_school_id: extract_berlin_school_id(doc)
          }
          
                 # Try to extract contact information from Berlin education statistics
                 # First check if we have an unambiguous match in the contact scraper
                 contact_info = @contact_scraper.get_contact_info(school_data[:name], [:phone, :email])
                 
                 if contact_info && contact_info.any?
                   # We have contact info from the reliable source
                   school_data.merge!(contact_info)
                 else
                   # Fallback: try to extract from the school's subpage
                   contact_info_from_subpage = extract_contact_from_subpage(doc)
                   school_data.merge!(contact_info_from_subpage) if contact_info_from_subpage && contact_info_from_subpage.any?
                 end
          
          # Only return if we have at least a name and address
          school_data if school_data[:name] && school_data[:address]
        end

        def extract_school_data_from_row(row_text, district_name)
          # Parse the row text to extract school name and address
          # Example: "Diesterweg-GymnasiumBöttgerstraße 213357 Berlin (Gesundbrunnen)"
          
          # Use regex to extract school name and address
          match = row_text.match(/^(.+?)([A-Za-zäöüßÄÖÜ\s]+?\d{5}\s+Berlin\s*\([^)]+\))/)
          
          if match
            school_name = match[1].strip
            address_part = match[2].strip
            
            # Clean up school name (remove extra spaces)
            school_name = school_name.gsub(/\s+/, ' ').strip
            
            # Extract address components
            address_match = address_part.match(/(.+?)\s+(\d{5})\s+Berlin\s*\(([^)]+)\)/)
            
            if address_match
              street = address_match[1].strip
              postal_code = address_match[2]
              neighborhood = address_match[3].strip
              full_address = "#{street}, #{postal_code} Berlin"
              
              return {
                name: school_name,
                address: full_address,
                district: district_name,
                city: neighborhood,
                federal: true,
                school_type: 'Gymnasium',
                school_base_data_website: "https://www.gymnasium-berlin.net/#{district_name.downcase.gsub(/\s+/, '-')}"
              }
            end
          end
          
          nil
        end

        def extract_school_name(doc)
          # Look for h2 tag with school name (skip the first one which is "Suchformular")
          h2_elements = doc.css('h2')
          h2_elements.each do |h2|
            text = h2.text.strip
            # Skip navigation elements and search form
            next if text.match?(/Suchformular|Schulen|Bezirke|Statistik|Termine|Sprachen|Profile|Tage der offenen Tür|Listen|Ferien|Gymnasien in Brandenburg|Hochschulen|Meistgelesen|Volltextsuche/i)
            # Return the first valid school name
            return text if text.length > 5
          end
          
          # Fallback: look for title in the page
          title = doc.at_css('title')
          return title.text.strip if title
          
          nil
        end

        def extract_address(doc)
          # Look for address in paragraph after h2
          paragraphs = doc.css('p')
          paragraphs.each do |p|
            text = p.text.strip
            # Check if this looks like an address (contains postal code and Berlin)
            if text.match?(/\d{5}\s+Berlin/)
              # Clean up the address format
              cleaned_address = text.gsub(/\s+/, ' ').strip
              
              # Fix malformed postal codes (e.g., "80-8414195" -> "80-84, 14195")
              cleaned_address = cleaned_address.gsub(/(\d+)-(\d+)(\d{5})/, '\1-\2, \3')
              
              # Fix other malformed patterns (e.g., "6A10247" -> "6A, 10247")
              cleaned_address = cleaned_address.gsub(/(\d+[A-Z])(\d{5})/, '\1, \2')
              
              # Fix patterns like "27/2813055" -> "27/28, 13055"
              cleaned_address = cleaned_address.gsub(/(\d+\/\d+)(\d{5})/, '\1, \2')
              
              # Fix patterns like "40–4413597" -> "40–44, 13597"
              cleaned_address = cleaned_address.gsub(/(\d+–\d+)(\d{5})/, '\1, \2')
              
              # Fix patterns like "72–7412205" -> "72–74, 12205"
              cleaned_address = cleaned_address.gsub(/(\d+–\d+)(\d{5})/, '\1, \2')
              
              # Fix patterns like "8a10179" -> "8a, 10179"
              cleaned_address = cleaned_address.gsub(/(\d+[a-z])(\d{5})/, '\1, \2')
              
              # Fix patterns like "1112683" -> "11, 12683"
              cleaned_address = cleaned_address.gsub(/(\d+)(\d{5})/, '\1, \2')
              
              return cleaned_address
            end
          end
          
          nil
        end

        def extract_district(doc)
          # Look for "Bezirk:" followed by link
          doc.css('p').each do |p|
            if p.text.include?('Bezirk:')
              link = p.at_css('a')
              return link.text.strip if link
            end
          end
          
          nil
        end

        def extract_city(doc)
          # Look for "Ortsteil:" followed by link
          doc.css('p').each do |p|
            if p.text.include?('Ortsteil:')
              link = p.at_css('a')
              return link.text.strip if link
            end
          end
          
          nil
        end

        def extract_school_number(doc)
          # Look for "Schulnummer:" followed by number
          doc.css('p').each do |p|
            if p.text.include?('Schulnummer:')
              match = p.text.match(/Schulnummer:\s*(\S+)/)
              return match[1] if match
            end
          end
          
          nil
        end

        def extract_students_count(doc)
          # Look for "Schüler:" followed by number
          doc.css('p').each do |p|
            if p.text.include?('Schüler:')
              match = p.text.match(/Schüler:\s*(\d+)/)
              return match[1].to_i if match
            end
          end
          
          nil
        end

        def extract_teachers_count(doc)
          # Look for "Lehrer:" followed by number
          doc.css('p').each do |p|
            if p.text.include?('Lehrer:')
              match = p.text.match(/Lehrer:\s*(\d+)/)
              return match[1].to_i if match
            end
          end
          
          nil
        end

        def extract_school_website(doc)
          # Look for the "Homepage" row and then get the link from the next row
          doc.css('table tr').each do |row|
            # Check if this row contains "Homepage"
            if row.text.include?('Homepage')
              # Get the next row which should contain the actual link
              next_row = row.next_element
              if next_row
                link = next_row.at_css('a[target="_blank"]')
                if link && link['href']&.start_with?('http')
                  return link['href']
                end
              end
            end
          end
          
          # Fallback: look for any homepage link in the table
          doc.css('table a[target="_blank"]').each do |link|
            href = link['href']
            if href&.start_with?('http')
              return href
            end
          end
          
          nil
        end

        def extract_languages(doc)
          # Look for languages in the table
          doc.css('table tr').each do |row|
            if row.text.include?('Sprachen')
              # Get the next row with languages
              next_row = row.next_element
              return next_row.text.strip if next_row
            end
          end
          
          nil
        end

        def extract_subjects(doc)
          # Look for Leistungskurse in the table
          doc.css('table tr').each do |row|
            if row.text.include?('Leistungskurse')
              # Get the next row with subjects
              next_row = row.next_element
              return next_row.text.strip if next_row
            end
          end
          
          nil
        end

        def extract_grade_5_availability(doc)
          # Look for "Ab Klasse 5 beginnende Züge:"
          doc.css('p').each do |p|
            if p.text.include?('Ab Klasse 5 beginnende Züge:')
              return p.text.include?('Ja')
            end
          end
          
          nil
        end

        def extract_schnelllernerklassen(doc)
          # Look for "Schnelllernerklassen:"
          doc.css('p').each do |p|
            if p.text.include?('Schnelllernerklassen:')
              return p.text.include?('Ja')
            end
          end
          
          nil
        end

        def extract_contact_from_subpage(doc)
          contact_info = {}
          
          # Look for email addresses in the page
          doc.css('a[href^="mailto:"]').each do |link|
            email = link['href'].gsub('mailto:', '').strip
            if email.match?(URI::MailTo::EMAIL_REGEXP)
              contact_info[:email] = email
              break
            end
          end
          
          # Look for phone numbers in the page text
          doc.text.scan(/0\d{2,3}\s*[\/\-]?\s*\d{6,}/).each do |phone_match|
            # Clean up the phone number
            phone = phone_match.gsub(/\s+/, ' ').strip
            if phone.match?(/^0\d{2,3}\s*[\/\-]?\s*\d{6,}$/)
              contact_info[:phone] = phone
              break
            end
          end
          
          contact_info
        end

        def extract_berlin_school_id(doc)
          # Search for "Schulnummer:" in the .field-name-schule section
          target_section = doc.at_css('.field-name-schule')
          return nil unless target_section
          
          # Find the paragraph containing "Schulnummer:"
          target_section.css('p').each do |p|
            if p.text.include?('Schulnummer:')
              # Extract ID after "Schulnummer:"
              match = p.text.match(/Schulnummer:\s*(\d{2}[A-Z]\d{2})/)
              return match[1] if match
            end
          end
          
          nil
        end
      end
    end
  end
end
