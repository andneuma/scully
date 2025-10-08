class AddRawEmailAddressesToPersonalNotes < ActiveRecord::Migration[8.0]
  def change
    add_column :personal_notes, :raw_email_addresses, :jsonb, default: []
  end
end
