class CreatePersonalNotes < ActiveRecord::Migration[8.0]
  def change
    create_table :personal_notes do |t|
      t.string :title
      t.boolean :public, default: false
      t.jsonb :shared_with_users, default: []
      t.references :school, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
