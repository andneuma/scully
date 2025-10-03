class RenameDescriptionToInformationAndAddSelfPortrait < ActiveRecord::Migration[8.0]
  def change
    # Update ActionText rich text records to rename description to information
    execute <<-SQL
      UPDATE action_text_rich_texts 
      SET name = 'information' 
      WHERE record_type = 'School' AND name = 'description'
    SQL
    
    # Add self_portrait as rich text field (will be handled by ActionText)
    # No need to add column as ActionText handles this automatically
  end
end
