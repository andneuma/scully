namespace :import do
  desc "Import Berlin schools from CSV (test mode - Heinrich-Hertz-Gymnasium only)"
  task :berlin_schools_test => :environment do
    require_relative '../importers/berlin_schools/importer'
    
    importer = Importers::BerlinSchools::Importer.new(
      use_capybara: false,
      test_mode: true,
      test_school: 'Heinrich-Hertz-Gymnasium'
    )
    
    importer.import
  end
  
  desc "Import Berlin schools from CSV (all schools, HTTP mode)"
  task :berlin_schools_all => :environment do
    require_relative '../importers/berlin_schools/importer'
    
    importer = Importers::BerlinSchools::Importer.new(
      use_capybara: false,
      test_mode: false
    )
    
    importer.import
  end
  
  desc "Import Berlin schools from CSV (all schools, Capybara mode)"
  task :berlin_schools_capybara => :environment do
    require_relative '../importers/berlin_schools/importer'
    
    importer = Importers::BerlinSchools::Importer.new(
      use_capybara: true,
      test_mode: false
    )
    
    importer.import
  end
  
  desc "Import random Berlin schools with Capybara (usage: rake import:berlin_schools_random[10])"
  task :berlin_schools_random, [:count] => :environment do |t, args|
    require_relative '../importers/berlin_schools/importer'
    
    count = args[:count]&.to_i || 5
    
    puts "Importing #{count} random schools with Capybara..."
    
    importer = Importers::BerlinSchools::Importer.new(
      use_capybara: true,
      random_mode: true,
      random_count: count
    )
    
    importer.import
  end
end
