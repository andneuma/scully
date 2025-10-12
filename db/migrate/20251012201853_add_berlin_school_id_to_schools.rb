class AddBerlinSchoolIdToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :berlin_school_id, :string
    add_index :schools, :berlin_school_id, unique: true
  end
end
