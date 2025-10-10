class MigrateSchoolTypesToJoinTable < ActiveRecord::Migration[8.0]
  def up
    # Copy existing school_type_id associations to join table
    execute <<-SQL
      INSERT INTO school_school_types (school_id, school_type_id, created_at, updated_at)
      SELECT id, school_type_id, created_at, updated_at
      FROM schools
      WHERE school_type_id IS NOT NULL
    SQL

    # Remove the old school_type_id column
    remove_column :schools, :school_type_id
  end

  def down
    # Add back the school_type_id column
    add_column :schools, :school_type_id, :bigint
    add_foreign_key :schools, :school_types

    # Copy data back from join table (taking first school_type for each school)
    execute <<-SQL
      UPDATE schools 
      SET school_type_id = (
        SELECT school_type_id 
        FROM school_school_types 
        WHERE school_school_types.school_id = schools.id 
        LIMIT 1
      )
    SQL

    # Drop the join table
    drop_table :school_school_types
  end
end
