class AddDegreesOverrideToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :degrees_override, :text, comment: "Array of degree IDs to override school_type's default degrees"
  end
end
