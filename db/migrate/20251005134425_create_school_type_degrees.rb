class CreateSchoolTypeDegrees < ActiveRecord::Migration[8.0]
  def change
    create_table :school_type_degrees do |t|
      t.references :school_type, null: false, foreign_key: true
      t.references :degree, null: false, foreign_key: true

      t.timestamps
    end
    
    add_index :school_type_degrees, [:school_type_id, :degree_id], unique: true
  end
end
