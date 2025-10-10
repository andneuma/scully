class CreateSchoolDegrees < ActiveRecord::Migration[8.0]
  def change
    create_table :school_degrees do |t|
      t.references :school, null: false, foreign_key: true
      t.references :degree, null: false, foreign_key: true

      t.timestamps
    end
    
    add_index :school_degrees, [:school_id, :degree_id], unique: true
  end
end
