class AdminUser < ApplicationRecord
  devise :database_authenticatable, :recoverable, :rememberable, :validatable,
         authentication_keys: [:username]

  validates :username, presence: true, uniqueness: true,
                       format: { with: /\A[a-z0-9_-]+\z/ }
end