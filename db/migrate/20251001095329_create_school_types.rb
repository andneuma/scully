class CreateSchoolTypes < ActiveRecord::Migration[8.0]
  def change
    create_table :school_types do |t|
      t.string :name, null: false
      t.text :text, null: false
      t.boolean :federal, null: false, default: false

      t.timestamps
    end

    add_index :school_types, :name, unique: true
  end
end
