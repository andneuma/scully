class AddTeacherStatsToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :teachers_count, :integer
  end
end
