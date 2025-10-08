class UpdateSchoolForLowEffortImporter < ActiveRecord::Migration[8.0]
  def change
    remove_column :schools, :berlin_schulverzeichnis_id, :string
    add_column :schools, :school_base_data_website, :string
    add_index :schools, :school_base_data_website
  end
end
