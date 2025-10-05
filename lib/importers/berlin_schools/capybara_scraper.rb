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
          data[:students_stats] = format_student_statistics_html(student_stats, source_url)
          data[:students_count] = calculate_total_students(student_stats)
        else
          puts "  ⚠️  No student statistics found"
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
          website: find('#ContentPlaceHolderMenuListe_HLinkWeb')['href'],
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
            sleep(3)
            
            if page.has_content?('Schulporträt') || page.has_content?('Schülerschaft')
              if page.has_css?('#ContentPlaceHolderMenuListe_GridViewJahrgansstufen')
                parse_student_statistics_table
              else
                parse_student_statistics_alternative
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
        
        table = find('#ContentPlaceHolderMenuListe_GridViewJahrgansstufen')
        
        # Extract table caption
        begin
          caption = table.find('caption')
          table_caption = caption.text.strip if caption
        rescue
          # No caption found, use default
        end
        
        rows = table.all('tr')[1..-2] # Skip header and total row
        
        rows.each do |row|
          cells = row.all('td')
          next if cells.count < 4
          
          grade = cells[0].text.strip
          total = cells[3].text.strip.to_i
          
          if total > 0
            student_stats[grade] = total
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
        
        tables = page.all('table')
        tables.each do |table|
          if table.text.include?('Jahrgangsstufe') || table.text.include?('Schüler')
            rows = table.all('tr')
            rows.each do |row|
              cells = row.all('td')
              next if cells.count < 2
              
              text = row.text
              if text.include?('Jahrgangsstufe') || text.include?('Kurshalbjahr')
                numbers = text.scan(/\d+/)
                if numbers.any?
                  grade = cells[0].text.strip
                  total = numbers.last.to_i
                  
                  if total > 0
                    student_stats[grade] = total
                  end
                end
              end
            end
          end
        end
        
        student_stats
      rescue => e
        {}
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
    end
  end
end
