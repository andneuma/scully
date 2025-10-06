module Importers
  module BerlinSchools
    class FallbackScraper
      include HTTParty
      
      def initialize
        self.class.base_uri 'https://www.bildung.berlin.de'
      end
      
      def scrape_school_data(url)
        response = self.class.get(url)
        doc = Nokogiri::HTML(response.body)
        
        general_div = doc.at('#divAllgemein')
        return {} unless general_div
        
        {
          name: extract_text(general_div, '#ContentPlaceHolderMenuListe_lblSchulname'),
          telephone: extract_text(general_div, '#ContentPlaceHolderMenuListe_lblTelefon'),
          email: extract_href(general_div, '#ContentPlaceHolderMenuListe_HLinkEMail'),
          school_website: extract_href(general_div, '#ContentPlaceHolderMenuListe_HLinkWeb'),
          street: extract_text(general_div, '#ContentPlaceHolderMenuListe_lblStrasse'),
          city: extract_text(general_div, '#ContentPlaceHolderMenuListe_lblOrt'),
          school_type_data: extract_school_type(general_div),
          information: build_description(general_div, url)
        }
      end
      
      private
      
      def extract_text(element, selector)
        element.at(selector)&.text&.strip
      end
      
      def extract_href(element, selector)
        href = element.at(selector)&.[]('href')
        return nil unless href
        href.include?('mailto:') ? href.gsub('mailto:', '') : href
      end
      
      def extract_school_type(element)
        # Extract from the new school type element
        school_type_text = extract_text(element, '#ContentPlaceHolderMenuListe_lblSchulart')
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
    end
  end
end
