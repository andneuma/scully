class AddHasAbiturToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :has_abitur, :boolean, default: false, null: false
  end
end
