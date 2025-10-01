class CreateMatches < ActiveRecord::Migration[7.2]
  def change
    create_table :matches do |t|
      t.references :school, null: false, foreign_key: true
      t.string :phrase
      t.datetime :found_at
      t.string :url
      t.boolean :notified

      t.timestamps
    end
  end
end
