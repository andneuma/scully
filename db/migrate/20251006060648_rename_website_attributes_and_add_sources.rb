class RenameWebsiteAttributesAndAddSources < ActiveRecord::Migration[8.0]
  def change
    # Rename website to school_website
    rename_column :schools, :website, :school_website
    
    # Rename website_dates to school_websites_open_school and change to array type
    rename_column :schools, :website_dates, :school_websites_open_school
    change_column :schools, :school_websites_open_school, :text, array: true, default: [], using: 'CASE WHEN school_websites_open_school IS NULL OR school_websites_open_school = \'\' THEN ARRAY[]::text[] ELSE ARRAY[school_websites_open_school] END'
    
    # Add new school_websites_sources column as array
    add_column :schools, :school_websites_sources, :text, array: true, default: []
  end
end
