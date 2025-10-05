class User < ApplicationRecord
  has_secure_password
  
  has_many :transactions
  validates :email, presence: true, uniqueness: true
  validates :password, presence: true, length: { minimum: 6 }

  before_save :downcase_email

  def downcase_email
    self.email = email.downcase
  end
end
