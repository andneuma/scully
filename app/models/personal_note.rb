class PersonalNote < ApplicationRecord
  belongs_to :school
  belongs_to :user
  has_rich_text :text

  validates :title, presence: true, length: { maximum: 255 }
  validates :public, inclusion: { in: [true, false] }
  validate :shared_with_users_present_if_private

  scope :public_notes, -> { where(public: true) }
  scope :private_notes, -> { where(public: false) }
  scope :shared_with_user, ->(user_id) { where("shared_with_users @> ?", [user_id].to_json) }

  private

  def shared_with_users_present_if_private
    if public == false && (shared_with_users.blank? || shared_with_users.empty?)
      errors.add(:shared_with_users, "can't be blank for private notes")
    end
  end
end
