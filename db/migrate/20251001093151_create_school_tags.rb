class CreateSchoolTags < ActiveRecord::Migration[8.0]
  def change
    create_table :school_tags do |t|
      t.references :school, null: false, foreign_key: true
      t.references :tag, null: false, foreign_key: true

      t.timestamps
    end

    add_index :school_tags, [:school_id, :tag_id], unique: true
  end
end
