class AddOpenSchoolDateToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :open_school_date, :string
  end
end
