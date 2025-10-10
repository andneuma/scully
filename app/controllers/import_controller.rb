class ImportController < ApplicationController
  def run_full_import
    begin
      # Run the low-effort import with new order
      importer = Importers::BerlinSchoolsLowEffort::Importer.new
      importer.import_all
      
      # Get final counts
      total_schools = School.count
      gemeinschaftsschulen = School.joins(:school_type).where(school_types: {name: 'Gemeinschaftsschule'}).count
      gymnasien = School.joins(:school_type).where(school_types: {name: 'Gymnasium'}).count
      sekundarschulen = School.joins(:school_type).where(school_types: {name: 'Sekundarschule'}).count
      
      render json: {
        success: true,
        total_schools: total_schools,
        gemeinschaftsschulen: gemeinschaftsschulen,
        gymnasien: gymnasien,
        sekundarschulen: sekundarschulen
      }
    rescue => e
      render json: {
        success: false,
        error: e.message
      }
    end
  end
end
