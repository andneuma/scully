#!/usr/bin/env ruby

require 'csv'
require 'nokogiri'
require 'httparty'

class BerlinSchoolImporter
  include HTTParty
  
  def initialize
    @csv_path = Rails.root.join('supplementary', 'berlin_schools.csv')
    @schools_created = 0
    @schools_updated = 0
    @errors = []
  end

  def import
    total_schools = CSV.read(@csv_path, headers: true, col_sep: ';').count
    puts "Starting Berlin schools import (#{total_schools} schools)..."
    puts "=" * 50
    
    current = 0
    CSV.foreach(@csv_path, headers: true, col_sep: ';') do |row|
      school_name = row['name_of_school']

      next unless school_name == 'Heinrich-Hertz-Gymnasium'
      
      print "[#{current}/#{total_schools}] Processing: #{school_name}... "
      
      begin
        school_data = scrape_school_data(row['link'])
        create_or_update_school(school_name, school_data, row)
        puts "✓"
        sleep(0.5) # Rate limiting protection
      rescue => e
        @errors << "#{school_name}: #{e.message}"
        puts "✗ (#{e.message})"
      end
    end
    
    print_summary
    
  end

  private

  def scrape_school_data(url)
    response = self.class.get(url)
    doc = Nokogiri::HTML(response.body)
    
    general_div = doc.at('#divAllgemein')
    return {} unless general_div
    
    {
      telephone: extract_text(general_div, '#ContentPlaceHolderMenuListe_lblTelefon'),
      email: extract_href(general_div, '#ContentPlaceHolderMenuListe_HLinkEMail'),
      website: extract_href(general_div, '#ContentPlaceHolderMenuListe_HLinkWeb'),
      street: extract_text(general_div, '#ContentPlaceHolderMenuListe_lblStrasse'),
      city: extract_text(general_div, '#ContentPlaceHolderMenuListe_lblOrt'),
      school_type: extract_school_type(general_div),
      information: build_description(general_div, url)
    }
  end

  def extract_text(element, selector)
    element.at(selector)&.text&.strip
  end

  def extract_href(element, selector)
    href = element.at(selector)&.[]('href')
    return nil unless href
    href.include?('mailto:') ? href.gsub('mailto:', '') : href
  end

  def extract_school_type(element)
    types = []
    types << 'Zweiter Bildungsweg' if element.at('#ContentPlaceHolderMenuListe_chkZweiterBildungsweg')&.[]('checked')
    types << 'Grundschulteil' if element.at('#ContentPlaceHolderMenuListe_chkGrundschulteil')&.[]('checked')
    types << 'Gymnasiale Oberstufe' if element.at('#ContentPlaceHolderMenuListe_chkGymnasialeOberstufe')&.[]('checked')
    types.join(', ')
  end

  def build_description(element, source_url)
    html_sections = []
    
    # Sprachen
    if sprachen = extract_text(element, "#ContentPlaceHolderMenuListe_lblSprachen")
      html_sections << "<h4>Sprachen</h4><p>#{sprachen}</p>"
    end
    
    # Leistungskurse
    if leistungskurse = extract_text(element, "#ContentPlaceHolderMenuListe_lblLeistungskurse")
      html_sections << "<h4>Leistungskurse</h4><p>#{leistungskurse}</p>"
    end
    
    # Angebote
    if angebote = extract_text(element, "#ContentPlaceHolderMenuListe_lblAngebote")
      html_sections << "<h4>Angebote</h4><p>#{angebote}</p>"
    end
    
    # Ausstattung
    if ausstattung = extract_text(element, "#ContentPlaceHolderMenuListe_lblAusstattung")
      html_sections << "<h4>Ausstattung</h4><p>#{ausstattung}</p>"
    end
    
    # Arbeitsgemeinschaften
    if ags = extract_text(element, "#ContentPlaceHolderMenuListe_lblAGs")
      html_sections << "<h4>Arbeitsgemeinschaften</h4><p>#{ags}</p>"
    end
    
    # Außerschulische Partner
    if partner = extract_text(element, "#ContentPlaceHolderMenuListe_lblPartner")
      html_sections << "<h4>Außerschulische Partner</h4><p>#{partner}</p>"
    end
    
    # Mittagessen
    if mittag = extract_text(element, "#ContentPlaceHolderMenuListe_lblMittag")
      html_sections << "<h4>Mittagessen</h4><p>#{mittag}</p>"
    end
    
    # Bemerkungen
    if bemerkungen = extract_text(element, "#ContentPlaceHolderMenuListe_lblBemerkungenSchulzweig")
      html_sections << "<h4>Besonderheiten</h4><p>#{bemerkungen}</p>"
    end
    
    # Add source citation at the bottom
    html_sections << "<p class=\"mt-5\"><em>Quelle: <a href=\"#{source_url}\" target=\"_blank\">#{source_url}</a></em></p>"
    
    html_sections.join('')
  end

  def create_or_update_school(name, data, csv_row)
    school = School.find_or_initialize_by(name: name)
    
    # Parse address components
    address_parts = parse_address(data[:city])
    
    # Build full address for geocoding
    full_address = "#{data[:street]}, #{address_parts[:postal_code]} #{address_parts[:city]}, Deutschland"
    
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
      information: data[:information]
    )
    
    if school.new_record?
      school.save!(validate: false) # Skip validations for import
      @schools_created += 1
    else
      school.save!(validate: false)
      @schools_updated += 1
    end
  end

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


  def print_summary
    puts "\n" + "=" * 50
    puts "Import Summary:"
    puts "Created: #{@schools_created}"
    puts "Updated: #{@schools_updated}"
    puts "Errors: #{@errors.count}"
    
    if @errors.any?
      puts "\nErrors:"
      @errors.each { |error| puts "  #{error}" }
    end
  end
end

# Run the importer
importer = BerlinSchoolImporter.new
importer.import
