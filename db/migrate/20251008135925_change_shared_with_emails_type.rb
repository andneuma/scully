class ChangeSharedWithEmailsType < ActiveRecord::Migration[8.0]
  def change
    # Clear existing data and change to jsonb
    execute "UPDATE personal_notes SET shared_with_emails = '[]'"
    change_column :personal_notes, :shared_with_emails, :jsonb, default: [], using: 'shared_with_emails::jsonb'
  end
end
