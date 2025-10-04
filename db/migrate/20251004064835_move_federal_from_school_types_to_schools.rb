class MoveFederalFromSchoolTypesToSchools < ActiveRecord::Migration[8.0]
  def up
    # Add federal column to schools table
    add_column :schools, :federal, :boolean, default: false, null: false
    
    # Copy federal status from school_types to schools
    School.includes(:school_type).find_each do |school|
      if school.school_type&.federal
        school.update_column(:federal, true)
      end
    end
    
    # Remove federal column from school_types table
    remove_column :school_types, :federal
  end
  
  def down
    # Add federal column back to school_types table
    add_column :school_types, :federal, :boolean, default: false, null: false
    
    # Copy federal status from schools to school_types
    SchoolType.find_each do |school_type|
      # Set federal to true if any school of this type is federal
      if school_type.schools.where(federal: true).exists?
        school_type.update_column(:federal, true)
      end
    end
    
    # Remove federal column from schools table
    remove_column :schools, :federal
  end
end
