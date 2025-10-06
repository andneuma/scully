class AddSpecializationToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :specialization, :string
  end
end
