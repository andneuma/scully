class AddStudentStatsToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :students_count, :integer
  end
end
