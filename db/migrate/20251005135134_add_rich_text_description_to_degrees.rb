class AddRichTextDescriptionToDegrees < ActiveRecord::Migration[8.0]
  def change
    # Remove the old text column
    remove_column :degrees, :description, :text
    
    # Rich text will be stored in action_text_rich_texts table
    # No column needed here - ActionText handles it automatically
  end
end