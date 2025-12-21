class User < ApplicationRecord
  has_many :ads, dependent: :destroy
  validates :name, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, if: -> { new_record? || password.present? }

  has_secure_password
  has_many :ads, dependent: :destroy

  def can_delete_ad?(ad)
    ad.user == self
  end

  def can_moderate?
    op == true
  end

  def self.authenticate(email, password)
    user = find_by(email: email)
    user if user && user.authenticate(password)
  end
end
