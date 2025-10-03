class AddGeodataToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :postal_code, :string
    add_column :schools, :district, :string
    add_column :schools, :street, :string
    add_column :schools, :city, :string
    add_column :schools, :country, :string
  end
end
