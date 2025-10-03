class User < ApplicationRecord
  has_secure_password

  has_many :subscriptions, dependent: :destroy
  has_many :schools, through: :subscriptions
  has_many :comments, dependent: :destroy
  has_many :comment_votes, dependent: :destroy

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
end
