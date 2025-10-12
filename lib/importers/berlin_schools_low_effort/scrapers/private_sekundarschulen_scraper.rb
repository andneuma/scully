module Importers
  module BerlinSchoolsLowEffort
    module Scrapers
      class PrivateSekundarschulenScraper
        BASE_URL = 'https://www.berliner-privatschulen.de/sekundarschulen'
        
        def initialize(options = {})
          @options = options
        end

        def scrape(limit: nil)
          puts "🏫 Scraping Private Sekundarschulen schools from #{BASE_URL}"
          
          # Step 1: Get list of schools with their detail page URLs
          school_links = extract_school_links
          puts "📋 Found #{school_links.count} private Sekundarschulen schools"
          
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
          
          puts "✅ Successfully scraped #{schools_data.count} private Sekundarschulen schools"
          schools_data
        end

        private

        def extract_school_links
          require 'nokogiri'
          require 'open-uri'
          
          school_links = []
          
          # Get the school list page
          doc = Nokogiri::HTML(URI.open(BASE_URL))
          
          # Extract school links from the table rows
          doc.css('table tr.odd, table tr.even').each do |row|
            cells = row.css('td')
            next if cells.length < 2
            
            # First cell contains school name and link
            title_cell = cells[1] # Second cell contains title and district
            next unless title_cell
            
            # Extract school name and link
            school_link_element = title_cell.at_css('strong a')
            next unless school_link_element
            
            school_name = school_link_element.text.strip
            href = school_link_element['href']
            next unless href
            
            # Clean up school name - remove "(Sekundarschule)" appendix
            school_name = school_name.gsub(/\s*\(Sekundarschule\)\s*$/, '').strip
            
            # Extract district from the text after <br>
            district_text = title_cell.text.strip
            # Remove the school name to get the district
            district = district_text.gsub(school_link_element.text.strip, '').strip
            # Clean up any extra whitespace or characters
            district = district.gsub(/^[,\s]+|[,\s]+$/, '').strip
            
            # Check if this looks like a valid school link
            if href.match?(/^\/[a-z0-9-]+$/) && school_name.length > 5
              detail_url = "https://www.berliner-privatschulen.de" + href
              
              # Avoid duplicates
              next if school_links.any? { |existing| existing[:name] == school_name }
              
              school_links << {
                name: school_name,
                detail_url: detail_url,
                district: district,
                federal: false,
                school_type: 'Integrierte Sekundarschule (ISS)'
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
            school_website: extract_school_website(doc),
            students_count: nil, # Not available on private school pages
            teachers_count: nil, # Not available on private school pages
            information: extract_profile_information(doc),
            federal: link_data[:federal],
            school_type: link_data[:school_type],
            school_base_data_website: link_data[:detail_url],
            berlin_school_id: extract_berlin_school_id(doc)
          }
          
          # Extract contact information
          contact_info = extract_contact_info(doc)
          school_data.merge!(contact_info) if contact_info.any?
          
          # Only return if we have at least a name and address
          school_data if school_data[:name] && school_data[:address]
        end

        def extract_school_name(doc)
          # Look for h1 tag with school name
          h1 = doc.at_css('h1')
          return h1.text.strip if h1 && h1.text.strip.length > 5
          
          # Fallback: look for title in the page
          title = doc.at_css('title')
          return title.text.strip if title
          
          nil
        end

        def extract_address(doc)
          # Look for address in paragraphs with postal code pattern
          paragraphs = doc.css('p')
          paragraphs.each do |p|
            text = p.text.strip
            # Check if this looks like an address (contains postal code and Berlin)
            if text.match?(/\d{5}\s+Berlin/)
              # Clean up the address format
              cleaned_address = text.gsub(/\s+/, ' ').strip
              return cleaned_address
            end
          end
          
          nil
        end

        def extract_district(doc)
          # Look for "Bezirk:" followed by text
          doc.css('p').each do |p|
            if p.text.include?('Bezirk:')
              # Extract text after "Bezirk:"
              match = p.text.match(/Bezirk:\s*(.+)/)
              return match[1].strip if match
            end
          end
          
          nil
        end

        def extract_city(doc)
          # Look for "Ortsteil:" followed by text
          doc.css('p').each do |p|
            if p.text.include?('Ortsteil:')
              # Extract text after "Ortsteil:"
              match = p.text.match(/Ortsteil:\s*(.+)/)
              return match[1].strip if match
            end
          end
          
          nil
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
          
          # Fallback: look for any external links that might be school websites
          doc.css('a[href^="http"]').each do |link|
            href = link['href']
            # Skip common non-school websites
            next if href.match?(/facebook\.com|twitter\.com|instagram\.com|youtube\.com|berliner-privatschulen\.de/)
            # Look for school-like domains
            if href.match?(/\.de$|\.eu$|\.org$/) && !href.match?(/berliner-privatschulen\.de/)
              return href
            end
          end
          
          nil
        end

        def extract_contact_info(doc)
          contact_info = {}
          
          # Look for email addresses in the page
          doc.css('a[href^="mailto:"]').each do |link|
            email = link['href'].gsub('mailto:', '').strip
            if email.match?(URI::MailTo::EMAIL_REGEXP)
              contact_info[:email] = email
              break
            end
          end
          
          # Look for phone numbers - be more specific to avoid encoded data
          # Look for phone numbers in specific contexts (not in encoded data)
          doc.css('p, div, span').each do |element|
            text = element.text.strip
            # Look for phone numbers that are clearly formatted
            if text.match?(/Tel\.?\s*:?\s*(\+?49\s*\(?0?\d{2,4}\)?\s*[\d\s\/\-]{6,})/)
              phone_match = text.match(/Tel\.?\s*:?\s*(\+?49\s*\(?0?\d{2,4}\)?\s*[\d\s\/\-]{6,})/)
              if phone_match
                phone = phone_match[1].strip
                # Validate it's a reasonable phone number (not too long)
                if phone.length < 30 && phone.match?(/^[\+]?[0-9\s\-\(\)]{7,}$/)
                  contact_info[:phone] = phone
                  break
                end
              end
            elsif text.match?(/^(\+?49\s*\(?0?\d{2,4}\)?\s*[\d\s\/\-]{6,})$/)
              phone = text.strip
              # Validate it's a reasonable phone number (not too long)
              if phone.length < 30 && phone.match?(/^[\+]?[0-9\s\-\(\)]{7,}$/)
                contact_info[:phone] = phone
                break
              end
            end
          end
          
          contact_info
        end

        def extract_berlin_school_id(doc)
          # Look for the specific field structure for private schools
          schulnummer_field = doc.at_css('.field-name-field-schulnummer')
          if schulnummer_field
            field_item = schulnummer_field.at_css('.field-item')
            if field_item
              school_id = field_item.text.strip
              # Validate the format (2 digits - 1 letter - 2 digits)
              if school_id.match?(/\A\d{2}[A-Z]\d{2}\z/)
                return school_id
              end
            end
          end
          
          nil
        end

        def extract_profile_information(doc)
          profile_sections = []
          
          # Extract main content from the page, but be more selective
          content_fields = doc.css('.field-name-toptext-schule, .field-name-body, .content')
          content_fields.each do |field|
            paragraphs = field.css('p').map(&:text).reject(&:empty?)
            if paragraphs.any?
              content_text = paragraphs.join(' ')
              # Filter out common footer/header content
              next if content_text.match?(/Impressum|Datenschutz|Startseite|Berlin|Brandenburg|Copyright|©|AGB|Nutzungsbedingungen/i)
              # Only include substantial content
              if content_text.length > 100 && content_text.length < 2000
                profile_sections << content_text
              end
            end
          end
          
          if profile_sections.any?
            formatted_content = "<h4>Schulprofil</h4>\n\n"
            formatted_content += profile_sections.join("\n\n")
            return formatted_content.strip
          end
          
          nil
        end
      end
    end
  end
end
