class AddBerlinSchulverzeichnisIdToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :berlin_schulverzeichnis_id, :string
    add_index :schools, :berlin_schulverzeichnis_id, unique: true
  end
end
