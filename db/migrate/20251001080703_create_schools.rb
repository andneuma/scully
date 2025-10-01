class CreateSchools < ActiveRecord::Migration[7.2]
  def change
    create_table :schools do |t|
      t.string :name
      t.text :address
      t.string :website
      t.datetime :last_checked

      t.timestamps
    end
  end
end
