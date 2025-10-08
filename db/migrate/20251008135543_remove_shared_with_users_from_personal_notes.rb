class RemoveSharedWithUsersFromPersonalNotes < ActiveRecord::Migration[8.0]
  def change
    remove_column :personal_notes, :shared_with_users, :jsonb
  end
end
