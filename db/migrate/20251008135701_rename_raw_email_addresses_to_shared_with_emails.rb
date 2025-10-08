class RenameRawEmailAddressesToSharedWithEmails < ActiveRecord::Migration[8.0]
  def change
    rename_column :personal_notes, :raw_email_addresses, :shared_with_emails
  end
end
