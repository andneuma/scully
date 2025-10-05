class CreateDemandStatistics < ActiveRecord::Migration[8.0]
  def change
    create_table :demand_statistics do |t|
      t.references :school, null: false, foreign_key: true
      t.string :school_year, null: false
      t.integer :available_spots
      t.integer :first_choices
      t.date :data_updated_at

      t.timestamps
    end
    
    add_index :demand_statistics, [:school_id, :school_year], unique: true
  end
end
