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
              
              # Extract contact data first
              contact_data = extract_contact_data
              
              # Extract student statistics
              student_data = extract_student_statistics
              contact_data.merge!(student_data) if student_data.any?
              
              # Extract teacher statistics  
              teacher_data = extract_teacher_statistics
              contact_data.merge!(teacher_data) if teacher_data.any?
              
              contact_data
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
        
        def extract_student_statistics
          begin
            if has_link?('Schülerzahl')
              puts "  📊 Extracting student statistics..."
              click_link('Schülerzahl')
              
              # Wait for the page to load
              sleep(2)
              
              # Wait for either the specific table or any table with student data
              if page.has_content?('Schulporträt') || page.has_content?('Schülerschaft')
                # Wait for any student statistics table to appear
                if page.has_css?('#ContentPlaceHolderMenuListe_GridViewJahrgansstufen', wait: 5) || 
                   page.has_css?('#ContentPlaceHolderMenuListe_GridviewBildungsgang', wait: 5)
                  student_stats = parse_student_statistics_table
                else
                  # Wait for any table with student data to appear
                  if page.has_css?('table', wait: 5)
                    student_stats = parse_student_statistics_alternative
                  else
                    student_stats = {}
                  end
                end
                
                if student_stats.any?
                  total_students = calculate_total_students(student_stats)
                  puts "  ✅ Found #{total_students} total students"
                  { students_count: total_students }
                else
                  puts "  ⚠️  No student statistics found"
                  {}
                end
              else
                puts "  ⚠️  Student statistics page not found"
                {}
              end
            else
              puts "  ⚠️  No student statistics link found"
              {}
            end
          rescue => e
            puts "  ⚠️  Student statistics extraction failed: #{e.message}"
            {}
          end
        end
        
        def extract_teacher_statistics
          begin
            # Navigate to the "Personal der Schule" page
            if has_link?('Personal der Schule')
              puts "  👥 Extracting teacher statistics..."
              personal_link = find('a', text: 'Personal der Schule', match: :first)
              personal_link.click
              
              # Wait for the page to load
              sleep(1)
              find('#ContentPlaceHolderMenuListe_GridViewPersonal')
              
              # Extract total teachers from the last row
              table = find('#ContentPlaceHolderMenuListe_GridViewPersonal')
              total_row = table.all('tr').last
              total_cells = total_row.all('td')
              
              if total_cells.length >= 4
                total_teachers = total_cells[3].text.strip.to_i
                puts "  ✅ Found #{total_teachers} total teachers"
                { teachers_count: total_teachers }
              else
                puts "  ⚠️  Could not extract teacher count"
                {}
              end
            else
              puts "  ⚠️  No teacher statistics link found"
              {}
            end
          rescue => e
            puts "  ⚠️  Teacher statistics extraction failed: #{e.message}"
            {}
          end
        end
        
        def parse_student_statistics_table
          student_stats = {}
          
          # Try to find either table type
          table = nil
          begin
            table = find('#ContentPlaceHolderMenuListe_GridViewJahrgansstufen')
          rescue
            begin
              table = find('#ContentPlaceHolderMenuListe_GridviewBildungsgang')
            rescue
              return {}
            end
          end
          
          # Parse table agnostically - look for any row that contains student information
          rows = table.all('tr')
          
          rows.each do |row|
            cells = row.all('td')
            next if cells.count < 2
            
            # Look for rows that contain student information
            row_text = row.text.strip
            if (row_text.match?(/Jahrgangsstufe|Klasse|Stufe|Jahrgang|Bildungsgang|Schulzweig/) && 
                !row_text.match?(/Insgesamt|Total|Summe|Header|Überschrift/)) ||
               (cells.count >= 3 && cells.last.text.strip.match?(/^\d+$/))
              # Try to extract grade/track and total from any column structure
              grade = cells[0].text.strip
              total = extract_total_from_row(cells, row_text)
              
              if total > 0 && grade.present? && !grade.match?(/Insgesamt|Total|Summe/)
                student_stats[grade] = total
              end
            end
          end
          
          student_stats
        rescue => e
          {}
        end
        
        def parse_student_statistics_alternative
          student_stats = {}
          
          # Wait a bit more for any dynamic content to load
          sleep(1)
          
          tables = page.all('table')
          
          tables.each do |table|
            table_text = table.text
            
            # Look for tables that contain student/grade information
            if table_text.include?('Jahrgangsstufe') || table_text.include?('Schüler') || table_text.include?('Klasse')
              rows = table.all('tr')
              
              rows.each do |row|
                cells = row.all('td')
                next if cells.count < 2
                
                row_text = row.text.strip
                
                # Look for any row that contains grade information
                if row_text.match?(/Jahrgangsstufe|Klasse|Stufe|Jahrgang/) && !row_text.match?(/Insgesamt|Total|Summe|Header|Überschrift/)
                  grade = cells[0].text.strip
                  total = extract_total_from_row(cells, row_text)
                  
                  if total > 0 && grade.present? && !grade.match?(/Insgesamt|Total|Summe/)
                    student_stats[grade] = total
                  end
                end
              end
            end
          end
          
          student_stats
        rescue => e
          {}
        end
        
        def extract_total_from_row(cells, row_text)
          # Try different strategies to find the total number of students
          
          # Strategy 1: Look for "Insgesamt" column (most common in new format)
          cells.each_with_index do |cell, index|
            if cell.text.strip.match?(/Insgesamt|Total|Summe/)
              # Look for the number in the same cell or adjacent cells
              numbers = cell.text.scan(/\d+/).map(&:to_i)
              return numbers.max if numbers.any?
            end
          end
          
          # Strategy 2: Look for the largest number in the row (excluding percentages)
          all_numbers = row_text.scan(/\d+/).map(&:to_i)
          # Filter out percentages and small numbers (likely percentages)
          significant_numbers = all_numbers.reject { |n| n < 10 || n > 1000 }
          return significant_numbers.max if significant_numbers.any?
          
          # Strategy 3: Look in the last column (often contains totals)
          if cells.count > 1
            last_cell_numbers = cells.last.text.scan(/\d+/).map(&:to_i)
            return last_cell_numbers.max if last_cell_numbers.any?
          end
          
          # Strategy 4: Look for the largest number in any cell
          all_numbers.max || 0
        end
        
        def calculate_total_students(student_stats)
          return 0 unless student_stats.any?
          
          student_stats.values.sum
        end
        
        def has_link?(text)
          page.has_link?(text)
        rescue
          false
        end
      end
    end
  end
end
