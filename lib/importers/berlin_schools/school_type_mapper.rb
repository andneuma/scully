module Importers
  module BerlinSchools
    class SchoolTypeMapper
      # Maps detailed Berlin school types to broader, consolidated categories
      # School types not in this mapping will be skipped during import
      SCHOOL_TYPE_MAPPING = {
        # Gymnasien → Gymnasium
        'Gymnasien' => 'Gymnasium',
        'Gymnasium' => 'Gymnasium',
        
        # Integrierte Sekundarschule → Integrierte Sekundarschule (ISS)
        'Integrierte Sekundarschule' => 'Integrierte Sekundarschule (ISS)',
        
        # Grundschule (keep as is)
        'Grundschule' => 'Grundschule',
        
        # Gemeinschaftsschule (keep as is)
        'Gemeinschaftsschule' => 'Gemeinschaftsschule',
        
        # Förderschulen → Förderschule (consolidate all types)
        'Förderschwerp.  -Lernen' => 'Förderschule',
        'Förderschwerp. - Geistige Entwicklung' => 'Förderschule',
        'Förderschwerp.  - Übrige' => 'Förderschule',
        'Förderschule' => 'Förderschule',
        
        # Berufliche Schulen
        'Berufliches Gymnasium' => 'Berufliches Gymnasium',
        'Berufsoberschule' => 'Berufsoberschule',
        'Fachoberschule' => 'Fachoberschule',
        'Fachschule' => 'Fachschule',
        
        # Berufsschule (consolidate with sonderpäd.)
        'Berufsschule' => 'Berufsschule',
        'Berufsschule mit sonderpäd. Aufgaben' => 'Berufsschule',
        
        # Berufsfachschule (include Wirtschafts- u. Verwaltungsschule)
        'Berufsfachschule' => 'Berufsfachschule',
        'Wirtschafts- u. Verwaltungsschule' => 'Berufsfachschule',
        
        # Freie Waldorfschule (keep as is)
        'Freie Waldorfschule' => 'Freie Waldorfschule'
        
        # EXCLUDED (not in mapping, will be skipped):
        # - Kosmetikschule
        # - Sonstige Ergänzungsschule
        # - Schulpraktisches Seminar
        # - Zweiter Bildungsweg
        # - Heilpraktikerschule
        # - Künstlerische Schule
        # - Ausländische Schule
        # - Sprachenschule
      }.freeze
      
      # Map a scraped school type to its consolidated version
      # Returns nil if the school type should be skipped
      def self.map(scraped_school_type)
        return nil if scraped_school_type.blank?
        
        mapped_type = SCHOOL_TYPE_MAPPING[scraped_school_type]
        
        if mapped_type.nil?
          puts "  ⊘ Skipping school type: '#{scraped_school_type}' (not in mapping)"
        end
        
        mapped_type
      end
      
      # Check if a school type should be imported
      def self.should_import?(scraped_school_type)
        !map(scraped_school_type).nil?
      end
      
      # Get all valid consolidated school types
      def self.consolidated_types
        SCHOOL_TYPE_MAPPING.values.uniq.sort
      end
    end
  end
end
