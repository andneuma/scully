class CreateSchoolSchoolTypes < ActiveRecord::Migration[8.0]
  def change
    create_table :school_school_types do |t|
      t.references :school, null: false, foreign_key: true
      t.references :school_type, null: false, foreign_key: true

      t.timestamps
    end

    add_index :school_school_types, [:school_id, :school_type_id], unique: true
  end
end
