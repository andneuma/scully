class EnablePostgis < ActiveRecord::Migration[8.0]
  def up
    # PostGIS not available, skip for now
    # We'll use regular PostgreSQL spatial functions
  end

  def down
    # No-op
  end
end
