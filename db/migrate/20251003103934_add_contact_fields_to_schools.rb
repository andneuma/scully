class AddContactFieldsToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :telephone, :string
    add_column :schools, :email, :string
  end
end
