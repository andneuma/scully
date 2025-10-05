class AddStatsDataToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :students_stats_data, :jsonb
    add_column :schools, :teachers_stats_data, :jsonb
  end
end
