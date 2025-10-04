class AddSpatialColumnsToSchools < ActiveRecord::Migration[8.0]
  def up
    # Add spatial point column for location using PostgreSQL's built-in point type
    add_column :schools, :location, :point
    
    # Create spatial index for fast queries
    add_index :schools, :location, using: :gist
    
    # Populate location column from existing latitude/longitude
    execute <<-SQL
      UPDATE schools 
      SET location = POINT(longitude, latitude) 
      WHERE latitude IS NOT NULL AND longitude IS NOT NULL;
    SQL
  end

  def down
    remove_index :schools, :location
    remove_column :schools, :location
  end
end
