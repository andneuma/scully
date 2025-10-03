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
          telephone: extract_text(general_div, '#ContentPlaceHolderMenuListe_lblTelefon'),
          email: extract_href(general_div, '#ContentPlaceHolderMenuListe_HLinkEMail'),
          website: extract_href(general_div, '#ContentPlaceHolderMenuListe_HLinkWeb'),
          street: extract_text(general_div, '#ContentPlaceHolderMenuListe_lblStrasse'),
          city: extract_text(general_div, '#ContentPlaceHolderMenuListe_lblOrt'),
          school_type: extract_school_type(general_div),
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
    end
  end
end
