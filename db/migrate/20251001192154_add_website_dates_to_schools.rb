class AddWebsiteDatesToSchools < ActiveRecord::Migration[8.0]
  def change
    add_column :schools, :website_dates, :string
  end
end
