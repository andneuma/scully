class RemoveLastCheckedFromSchools < ActiveRecord::Migration[8.0]
  def change
    remove_column :schools, :last_checked, :datetime
  end
end
