module Importers
  module BerlinSchools
    class CapybaraScraper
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
      
      def scrape_school_data(url)
        visit(url)
        find('#divAllgemein')
        
        data = extract_basic_data
        student_stats = extract_student_statistics
        
        if student_stats.any?
          puts "  ✅ Student statistics found (#{student_stats.count} grades)"
          source_url = page.current_url
          
          # Store structured JSON data with metadata and column definitions
          caption = student_stats.delete(:caption)
          school_year = extract_school_year_from_caption(caption)
          
          # Build structured table format
          data[:students_stats_data] = {
            "caption" => caption || "Schülerschaft",
            "school_year" => school_year,
            "source_url" => source_url,
            "columns" => [
              {"name" => "Jahrgangsstufe", "type" => "text", "align" => "left"},
              {"name" => "Schüler*innen", "type" => "number", "align" => "right"}
            ],
            "rows" => student_stats.map { |grade, count| [grade, count] }
          }
          data[:students_count] = calculate_total_students(student_stats)
          
          # Keep old HTML format for backwards compatibility (for now)
          # students_stats removed - using JSONB format instead
        else
          puts "  ⚠️  No student statistics found"
        end
        
        # Extract teacher statistics
        teacher_data = extract_teacher_statistics(url)
        if teacher_data[:teachers_count]
          puts "  ✅ Teacher statistics found (#{teacher_data[:teachers_count]} total)"
          data[:teachers_count] = teacher_data[:teachers_count]
          
          # Store structured JSON data
          data[:teachers_stats_data] = teacher_data[:json_data] if teacher_data[:json_data]
          
          # Keep old HTML format for backwards compatibility (for now)
          data[:teachers_stats] = teacher_data[:teachers_stats]
        else
          puts "  ⚠️  No teacher statistics found"
        end
        
        data
      rescue => e
        puts "  ❌ Capybara scraping failed: #{e.message}"
        {}
      end
      
      private
      
      def extract_basic_data
        {
          telephone: find('#ContentPlaceHolderMenuListe_lblTelefon').text.strip,
          email: find('#ContentPlaceHolderMenuListe_HLinkEMail')['href'].gsub('mailto:', ''),
          school_website: find('#ContentPlaceHolderMenuListe_HLinkWeb', visible: false)['href'],
          street: find('#ContentPlaceHolderMenuListe_lblStrasse').text.strip,
          city: find('#ContentPlaceHolderMenuListe_lblOrt').text.strip,
          school_type_data: extract_school_type,
          information: build_description
        }
      rescue => e
        puts "  ⚠️  Basic data extraction failed: #{e.message}"
        {}
      end
      
      def extract_school_type
        # Extract from the new school type element
        school_type_text = find('#ContentPlaceHolderMenuListe_lblSchulart').text.strip
        return nil if school_type_text.blank?
        
        # Parse the school type and federal status
        # Format: "Grundschule ( öffentlich )" or "Gymnasium ( privat )"
        if school_type_text.match(/^(.+?)\s*\(\s*(.+?)\s*\)\s*$/)
          school_type_name = $1.strip
          federal_status = $2.strip.downcase
          
          {
            name: school_type_name,
            federal: federal_status == 'öffentlich' || federal_status == 'staatlich'
          }
        else
          # Fallback: just the school type name without federal info
          {
            name: school_type_text.strip,
            federal: false
          }
        end
      rescue => e
        puts "  ⚠️  School type extraction failed: #{e.message}"
        nil
      end
      
      def has_checked?(selector)
        find(selector).checked?
      rescue
        false
      end
      
      def build_description
        html_sections = []
        
        # Extract all the description sections
        sections = {
          'Sprachen' => '#ContentPlaceHolderMenuListe_lblSprachen',
          'Leistungskurse' => '#ContentPlaceHolderMenuListe_lblLeistungskurse',
          'Angebote' => '#ContentPlaceHolderMenuListe_lblAngebote',
          'Ausstattung' => '#ContentPlaceHolderMenuListe_lblAusstattung',
          'Arbeitsgemeinschaften' => '#ContentPlaceHolderMenuListe_lblAGs',
          'Außerschulische Partner' => '#ContentPlaceHolderMenuListe_lblPartner',
          'Mittagessen' => '#ContentPlaceHolderMenuListe_lblMittag',
          'Besonderheiten' => '#ContentPlaceHolderMenuListe_lblBemerkungenSchulzweig'
        }
        
        sections.each do |title, selector|
          begin
            text = find(selector).text.strip
            html_sections << "<h4>#{title}</h4><p>#{text}</p>" unless text.blank?
          rescue
            # Element not found, skip
          end
        end
        
        # Add source citation
        source_url = page.current_url
        html_sections << "<p class=\"mt-5\"><em>Quelle: <a href=\"#{source_url}\" target=\"_blank\">#{source_url}</a></em></p>"
        
        html_sections.join('')
      end
      
      def extract_student_statistics
        begin
          if has_link?('Schülerzahl')
            click_link('Schülerzahl')
            
            # Wait for the page to load and ensure we're on the right page
            sleep(2)
            
            # Wait for either the specific table or any table with student data
            if page.has_content?('Schulporträt') || page.has_content?('Schülerschaft')
              # Wait for any student statistics table to appear
              if page.has_css?('#ContentPlaceHolderMenuListe_GridViewJahrgansstufen', wait: 5) || 
                 page.has_css?('#ContentPlaceHolderMenuListe_GridviewBildungsgang', wait: 5)
                parse_student_statistics_table
              else
                # Wait for any table with student data to appear
                if page.has_css?('table', wait: 5)
                  parse_student_statistics_alternative
                else
                  {}
                end
              end
            else
              {}
            end
          else
            {}
          end
        rescue => e
          {}
        end
      end
      
      def parse_student_statistics_table
        student_stats = {}
        table_caption = ""
        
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
        
        # Extract table caption
        begin
          caption = table.find('caption')
          table_caption = caption.text.strip if caption
        rescue
          # No caption found, use default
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
        
        # Store caption for later use
        student_stats[:caption] = table_caption if table_caption.present?
        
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
      
      def format_student_statistics_html(student_stats, source_url)
        return "" unless student_stats.any?
        
        # Extract caption if present
        caption = student_stats.delete(:caption)
        
        # Calculate total from remaining stats (excluding caption)
        total_count = student_stats.values.sum
        
        # Use caption as headline if available, otherwise default
        # Use I18n-compatible syntax for translation
        headline = caption.present? ? caption : "<%= t('schools.student_stats.by_grade') %>"
        
        html = "<h4>#{headline}</h4>"
        html += "<div class=\"student-stats-list\">"
        student_stats.each do |grade, count|
          # Only display non-zero counts
          if count.to_i > 0
            html += "<div class=\"d-flex justify-content-between align-items-center py-2 border-bottom\">"
            html += "<span class=\"fw-bold\">#{grade}</span>"
            html += "<span class=\"text-muted\">#{count} <%= t('schools.student_stats.students') %></span>"
            html += "</div>"
          end
        end
        # Add total row with I18n-compatible syntax
        html += "<div class=\"d-flex justify-content-between align-items-center py-2 fw-bold border-top border-2\">"
        html += "<span><%= t('schools.student_stats.total') %></span>"
        # Display "Nicht angegeben" if total is 0
        if total_count > 0
          html += "<span>#{total_count} <%= t('schools.student_stats.students') %></span>"
        else
          html += "<span><%= t('schools.table.not_available') %></span>"
        end
        html += "</div>"
        html += "</div>"
        
        # Add source citation at the bottom (same as information field)
        html += "<p class=\"mt-5\"><em>Quelle: <a href=\"#{source_url}\" target=\"_blank\">#{source_url}</a></em></p>"
        
        html
      end
      
      def calculate_total_students(student_stats)
        return 0 unless student_stats.any?
        
        student_stats.values.sum
      end
      
      def add_student_stats_to_information(information, student_stats)
        return information unless student_stats.any?
        
        stats_html = "<h4>Schülerzahlen nach Jahrgang</h4><ul>"
        student_stats.each do |grade, count|
          stats_html += "<li>#{grade}: #{count} Schüler</li>"
        end
        stats_html += "</ul>"
        
        # Insert before the source citation
        information.gsub(/<p class="mt-5"><em>Quelle:/, "#{stats_html}<p class=\"mt-5\"><em>Quelle:")
      end
      
      # Extract teacher statistics from the "Personal der Schule" page
      def extract_school_year_from_caption(caption)
        return nil unless caption.present?
        
        # Extract year like "2024/25" from caption like "Schülerschaft 2024/25"
        match = caption.match(/(\d{4}\/\d{2})/)
        if match
          # Convert "2024/25" to "24/25"
          full_year = match[1]
          year_parts = full_year.split('/')
          "#{year_parts[0][-2..-1]}/#{year_parts[1]}"
        end
      end
      
      def extract_teacher_statistics(base_url)
        begin
          # Navigate to the "Personal der Schule" page
          # Find the link with the text "Personal der Schule"
          personal_link = find('a', text: 'Personal der Schule', match: :first)
          personal_link.click
          
          # Wait for the page to load
          sleep 1
          find('#ContentPlaceHolderMenuListe_GridViewPersonal')
          
          # Extract teacher data from the table
          teacher_stats_data = []
          total_teachers = 0
          
          # Find all rows in the table (skip header and total row)
          table = find('#ContentPlaceHolderMenuListe_GridViewPersonal')
          rows = table.all('tr')[1..-2] # Skip header (first) and total (last) rows
          
          rows.each do |row|
            cells = row.all('td')
            next if cells.length < 4
            
            category = cells[0].text.strip
            female_percent = cells[1].text.strip
            male_percent = cells[2].text.strip
            count = cells[3].text.strip.to_i
            
            teacher_stats_data << {
              category: category,
              female_percent: female_percent,
              male_percent: male_percent,
              count: count
            }
          end
          
          # Extract total from the last row
          total_row = table.all('tr').last
          total_cells = total_row.all('td')
          totals_array = nil
          if total_cells.length >= 4
            total_teachers = total_cells[3].text.strip.to_i
            # Extract total row data
            totals_array = [
              total_cells[0].text.strip,  # "Insgesamt"
              total_cells[1].text.strip,  # e.g. "63 %"
              total_cells[2].text.strip,  # e.g. "37 %"
              total_teachers
            ]
          end
          
          # Get the school year from the caption
          caption = table.find('caption').text.strip rescue 'Personal'
          school_year = extract_school_year_from_caption(caption)
          
          # Get the source URL
          source_url = page.current_url
          
          # Format the HTML similar to student statistics (for backwards compatibility)
          teachers_stats_html = format_teacher_statistics_html(teacher_stats_data, caption, source_url)
          
          # Prepare structured JSON data with metadata and column definitions
          json_data = {
            "caption" => caption,
            "school_year" => school_year,
            "source_url" => source_url,
            "columns" => [
              {"name" => "Bezeichnung", "type" => "text", "align" => "left"},
              {"name" => "Weiblich (in %)", "type" => "percent", "align" => "right"},
              {"name" => "Männlich (in %)", "type" => "percent", "align" => "right"},
              {"name" => "Insgesamt", "type" => "number", "align" => "right"}
            ],
            "rows" => teacher_stats_data.map { |row| [row[:category], row[:female_percent], row[:male_percent], row[:count]] },
            "totals" => totals_array
          }
          
          {
            teachers_count: total_teachers,
            teachers_stats: teachers_stats_html,
            json_data: json_data
          }
        rescue => e
          puts "    ⚠️  Could not extract teacher statistics: #{e.message}"
          { teachers_count: nil, teachers_stats: nil }
        end
      end
      
      # Format teacher statistics as HTML (similar to student statistics)
      def format_teacher_statistics_html(teacher_data, caption, source_url)
        return "" unless teacher_data.any?
        
        html = "<div class=\"teacher-stats-content\">"
        html += "<h5 class=\"mb-3\">#{caption}</h5>"
        
        # Header row
        html += "<div class=\"d-flex fw-bold border-bottom border-2 py-2 bg-light\">"
        html += "<div class=\"flex-fill\"><%= t('schools.teacher_stats.category') %></div>"
        html += "<div class=\"text-end\" style=\"min-width: 100px;\"><%= t('schools.teacher_stats.female_percent') %></div>"
        html += "<div class=\"text-end\" style=\"min-width: 100px;\"><%= t('schools.teacher_stats.male_percent') %></div>"
        html += "<div class=\"text-end\" style=\"min-width: 80px;\"><%= t('schools.teacher_stats.count') %></div>"
        html += "</div>"
        
        # Data rows
        teacher_data.each do |row|
          html += "<div class=\"d-flex border-bottom py-2\">"
          html += "<div class=\"flex-fill\">#{row[:category]}</div>"
          html += "<div class=\"text-end text-muted\" style=\"min-width: 100px;\">#{row[:female_percent]}%</div>"
          html += "<div class=\"text-end text-muted\" style=\"min-width: 100px;\">#{row[:male_percent]}%</div>"
          html += "<div class=\"text-end fw-bold\" style=\"min-width: 80px;\">#{row[:count]}</div>"
          html += "</div>"
        end
        
        html += "</div>"
        
        # Add source citation at the bottom
        html += "<p class=\"mt-5\"><em>Quelle: <a href=\"#{source_url}\" target=\"_blank\">#{source_url}</a></em></p>"
        
        html
      end
    end
  end
end
