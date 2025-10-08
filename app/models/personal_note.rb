class PersonalNote < ApplicationRecord
  belongs_to :school
  belongs_to :user
  has_rich_text :text

  # Virtual attribute for email addresses input
  attr_accessor :email_addresses

  # Getter method to populate email_addresses from shared_with_emails
  def email_addresses
    @email_addresses ||= (shared_with_emails || []).join(', ')
  end

  def sharing_status
    if public? && (shared_with_emails || []).empty?
      :public
    elsif (shared_with_emails || []).present?
      :shared
    else
      :private
    end
  end

  validates :title, presence: true, length: { maximum: 255 }
  validates :public, inclusion: { in: [true, false] }
  validate :email_addresses_format

  scope :public_notes, -> { where(public: true) }
  scope :private_notes, -> { where(public: false) }
  scope :shared_with_user, ->(user) { 
    where("shared_with_emails @> ?", [user.email].to_json)
  }
  scope :visible_to_user, ->(user) {
    if user
      where("public = true OR user_id = ? OR shared_with_emails @> ?", user.id, [user.email].to_json)
    else
      where("public = true AND (shared_with_emails IS NULL OR shared_with_emails = '[]'::jsonb)")
    end
  }

  before_save :process_email_addresses

  private


  def email_addresses_format
    return if email_addresses.blank?
    
    emails = email_addresses.split(/[,\n]/).map(&:strip).reject(&:blank?)
    invalid_emails = emails.reject(&:is_email?)
    
    if invalid_emails.any?
      errors.add(:email_addresses, "contains invalid email addresses: #{invalid_emails.join(', ')}")
    end
  end


  def process_email_addresses
    if email_addresses.blank?
      self.shared_with_emails = []
    else
      emails = email_addresses.split(/[,\n]/).map(&:strip).reject(&:blank?)
      self.shared_with_emails = emails
    end
  end
end
