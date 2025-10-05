class CreateDegrees < ActiveRecord::Migration[8.0]
  def change
    create_table :degrees do |t|
      t.string :abbreviation, null: false
      t.string :name, null: false
      t.text :description

      t.timestamps
    end
    
    add_index :degrees, :abbreviation, unique: true
  end
end
