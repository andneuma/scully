class CleanupController < ApplicationController
  def remove_invalid_schools
    # List of invalid school names that should be removed
    invalid_names = [
      'Nachfrage',
      'Tag der offenen Tür', 
      'Belastungsstufen',
      'Schüler mit Migrationshintergrund',
      'Schulnummern',
      'Anmeldeverfahren'
    ]
    
    invalid_schools = School.where(name: invalid_names)
    count = invalid_schools.count
    
    if count > 0
      invalid_schools.destroy_all
      render plain: "Removed #{count} invalid schools: #{invalid_names.join(', ')}"
    else
      render plain: "No invalid schools found"
    end
  end
  
  def test_fixed_scraper
    # Test the fixed scraper
    scraper = Importers::BerlinSchoolsLowEffort::Scrapers::FederalGemeinschaftsschulenScraper.new
    data = scraper.scrape(limit: 5)
    
    render json: {
      success: true,
      schools_found: data.count,
      school_names: data.map { |s| s[:name] }
    }
  end
end
