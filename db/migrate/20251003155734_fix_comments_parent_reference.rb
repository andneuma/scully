class FixCommentsParentReference < ActiveRecord::Migration[8.0]
  def change
    # Remove the incorrect foreign key constraint
    remove_foreign_key :comments, :parents if foreign_key_exists?(:comments, :parents)
    
    # Add the correct foreign key constraint to comments table itself
    add_foreign_key :comments, :comments, column: :parent_id
  end
end
