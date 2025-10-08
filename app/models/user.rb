class User < ApplicationRecord
  has_secure_password

  has_many :subscriptions, dependent: :destroy
  has_many :schools, through: :subscriptions
  has_many :comments, dependent: :destroy
  has_many :comment_votes, dependent: :destroy
  has_many :personal_notes, dependent: :destroy

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true

  def subscribed_to?(school)
    schools.include?(school)
  end

  def subscribe_to(school)
    subscriptions.find_or_create_by(school: school)
  end

  def unsubscribe_from(school)
    subscriptions.where(school: school).destroy_all
  end

  def update_with_password(params)
    current_password = params.delete(:current_password)
    
    if current_password.blank?
      errors.add(:current_password, "can't be blank")
      return false
    end
    
    unless authenticate(current_password)
      errors.add(:current_password, "is incorrect")
      return false
    end
    
    # Remove blank password fields if user doesn't want to change password
    if params[:password].blank?
      params.delete(:password)
      params.delete(:password_confirmation)
    end
    
    update(params)
  end
end
