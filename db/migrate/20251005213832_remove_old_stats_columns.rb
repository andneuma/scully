class RemoveOldStatsColumns < ActiveRecord::Migration[8.0]
  def up
    # Remove ActionText rich text records for students_stats and teachers_stats
    # (The has_rich_text associations will be removed from the model)
    ActionText::RichText.where(name: 'students_stats', record_type: 'School').delete_all
    ActionText::RichText.where(name: 'teachers_stats', record_type: 'School').delete_all
  end
  
  def down
    # Cannot reverse - data has been migrated to JSONB
    raise ActiveRecord::IrreversibleMigration
  end
end
