class AdminUser < ApplicationRecord
  devise :database_authenticatable, :recoverable, :rememberable, :validatable,
         authentication_keys: [:username]

  validates :username, presence: true, uniqueness: true, length: { maximum: 40 },
                       format: { with: /\A[a-z0-9_-]+\z/ }
end