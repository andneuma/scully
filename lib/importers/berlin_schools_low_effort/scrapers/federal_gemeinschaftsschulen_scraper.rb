module Importers
  module BerlinSchoolsLowEffort
    module Scrapers
      class FederalGemeinschaftsschulenScraper
        BASE_URL = 'https://www.sekundarschulen-berlin.de/gemeinschaftsschulen'
        
        def initialize(options = {})
          @options = options
          @contact_scraper = ContactDataScraper.new
        end

        def scrape(limit: nil)
          puts "🏫 Scraping Federal Gemeinschaftsschulen from #{BASE_URL}"
          
          # Step 1: Get list of schools with their detail page URLs
          school_links = extract_school_links
          puts "📋 Found #{school_links.count} federal Gemeinschaftsschulen schools"
          
          # Apply limit if specified
          if limit
            school_links = school_links.first(limit)
            puts "Limiting to first #{limit} schools for testing"
          end
          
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
          
          puts "✅ Successfully scraped #{schools_data.count} federal Gemeinschaftsschulen schools"
          schools_data
        end

        private

        def extract_school_links
          require 'nokogiri'
          require 'open-uri'
          
          school_links = []
          
          # Get the Gemeinschaftsschulen page
          doc = Nokogiri::HTML(URI.open(BASE_URL))
          
          # Extract school links from the single-column table
          # Target: .field-name-field-gemeinschulview table.views-table tbody tr
          doc.css('.field-name-field-gemeinschulview table.views-table tbody tr').each do |row|
            # Each row has one cell with school name + district
            cell = row.at_css('td.views-field.views-field-title')
            next unless cell
            
            # Extract school name from <strong><a> structure
            link = cell.at_css('strong a')
            next unless link
            
            school_name = link.text.strip
            href = link['href']
            
            # Extract district from text after <br> tag
            # The structure is: <strong><a>School Name</a></strong><br>District
            district = nil
            if cell.text.include?('<br>')
              # Split by <br> and get the part after it
              parts = cell.text.split('<br>')
              district = parts[1]&.strip if parts.length > 1
            end
            
            # Fallback: extract district from full text after school name
            if district.blank?
              full_text = cell.text.strip
              district = full_text.gsub(school_name, '').strip
            end
            
            # Check if this looks like a school link
            if href&.match?(/^\/[a-z0-9-]+$/) && 
               school_name.length > 5 && 
               !school_name.match?(/Navigation|Karte|Statistik|Links|Berufliche|Volkshochschul|Zum Seitenanfang|Markt der Oberschulen|Sekundarschulen|Privatgymnasien|Home|Gymnasien|Direkt|Inhalt|Nachfrage|Tag der offenen Tür|Belastungsstufen|Schüler mit Migrationshintergrund|Schulnummern|Anmeldeverfahren|Private Gemeinschaftsschulen|Grundschulen in Berlin|Sekundarschulen mit gymnasialer Oberstufe|Sekundarschulen von A bis Z/i)
              
              detail_url = "https://www.sekundarschulen-berlin.de" + href
              
              # All schools on this page are Gemeinschaftsschulen
              school_type = 'Gemeinschaftsschule'
              
              # Avoid duplicates
              next if school_links.any? { |existing| existing[:name] == school_name }
              
              school_links << {
                name: school_name,
                detail_url: detail_url,
                district: district,
                federal: true,
                school_type: school_type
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
            district: extract_district(doc) || link_data[:district],
            city: extract_city(doc),
            school_number: extract_school_number(doc),
            students_count: extract_students_count(doc),
            teachers_count: extract_teachers_count(doc),
            school_website: extract_school_website(doc) || link_data[:detail_url], # Fallback to detail page if no website found
            languages: extract_languages(doc),
            subjects: extract_subjects(doc),
            information: extract_profile_information(doc),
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
          
          # Return school data even if address is missing - we'll handle incomplete data later
          school_data if school_data[:name]
        end

        def extract_school_name(doc)
          # Look for h1 or h2 tag with school name
          h1 = doc.at_css('h1')
          return h1.text.strip if h1 && h1.text.strip.length > 5
          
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
          # Look for address in paragraph after h1/h2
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
          # Extract from statistics table - get the last row's student count
          # Look for the table with "Schuljahr" header (the actual data table)
          stats_section = doc.at_css('.field-name-statistik-einzelschule')
          return nil unless stats_section
          
          # Find the table with "Schuljahr" in the header
          data_table = stats_section.css('table').find do |table|
            header_row = table.at_css('tr')
            header_row&.text&.include?('Schuljahr')
          end
          
          return nil unless data_table
          
          # Get all data rows (skip header)
          rows = data_table.css('tr')[1..-1] # Skip header row
          return nil if rows.empty?
          
          # Get the last row
          last_row = rows.last
          student_cell = last_row.css('td')[1] # Second column (Schüler)
          return nil unless student_cell
          
          student_count = student_cell.text.strip.to_i
          student_count > 0 ? student_count : nil
        end

        def extract_teachers_count(doc)
          # Extract from statistics table - get the last row's teacher count
          # Look for the table with "Schuljahr" header (the actual data table)
          stats_section = doc.at_css('.field-name-statistik-einzelschule')
          return nil unless stats_section
          
          # Find the table with "Schuljahr" in the header
          data_table = stats_section.css('table').find do |table|
            header_row = table.at_css('tr')
            header_row&.text&.include?('Schuljahr')
          end
          
          return nil unless data_table
          
          # Get all data rows (skip header)
          rows = data_table.css('tr')[1..-1] # Skip header row
          return nil if rows.empty?
          
          # Get the last row
          last_row = rows.last
          teacher_cell = last_row.css('td')[2] # Third column (Lehrer)
          return nil unless teacher_cell
          
          teacher_count = teacher_cell.text.strip.to_i
          teacher_count > 0 ? teacher_count : nil
        end

        def extract_school_website(doc)
          # Look for the homepage field specifically
          homepage_field = doc.at_css('.field-name-field-homepage')
          if homepage_field
            link = homepage_field.at_css('a[target="_blank"]')
            if link && link['href']&.start_with?('http')
              return link['href']
            end
          end
          
          # Fallback: look for any homepage link in the document
          doc.css('a[target="_blank"]').each do |link|
            href = link['href']
            if href&.start_with?('http')
              return href
            end
          end
          
          # Additional fallback: look for any external links that might be school websites
          doc.css('a[href^="http"]').each do |link|
            href = link['href']
            # Skip common non-school websites
            next if href.match?(/facebook\.com|twitter\.com|instagram\.com|youtube\.com|berlin\.de|bildung\.berlin\.de/)
            # Look for school-like domains
            if href.match?(/\.de$|\.eu$|\.org$/) && !href.match?(/berlin\.de|bildung\.berlin\.de/)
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

        def extract_profile_information(doc)
          profile_sections = []
          
          # Extract Schwerpunkte (focus areas) from field-name-toptext-schule-ii
          schwerpunkte_field = doc.at_css('.field-name-toptext-schule-ii')
          if schwerpunkte_field
            paragraphs = schwerpunkte_field.css('p').map(&:text).reject(&:empty?)
            if paragraphs.any?
              schwerpunkte_text = paragraphs.join(' ')
              profile_sections << "<p class=\"my-3\"><strong>Schwerpunkte:</strong> #{schwerpunkte_text}</p>"
            end
          end
          
          # Extract Fremdsprachen (foreign languages) from field-name-field-fremdsprachen
          fremdsprachen_field = doc.at_css('.field-name-field-fremdsprachen')
          if fremdsprachen_field
            fremdsprachen_text = fremdsprachen_field.at_css('.field-item').text.strip
            if fremdsprachen_text.present?
              profile_sections << "<p class=\"my-3\"><strong>Fremdsprachen:</strong> #{fremdsprachen_text}</p>"
            end
          end
          
          if profile_sections.any?
            formatted_content = "<h4>Schulprofil</h4>\n\n"
            formatted_content += profile_sections.join("\n\n")
            return formatted_content.strip
          end
          
          nil
        end

        def extract_berlin_school_id(doc)
          # Search for "Schulnummer:" in the .field-name-toptext-schule section
          target_section = doc.at_css('.field-name-toptext-schule')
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
