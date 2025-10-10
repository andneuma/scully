class RemoveHasAbiturFromSchools < ActiveRecord::Migration[8.0]
  def change
    remove_column :schools, :has_abitur, :boolean
  end
end
