class Customer < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable,
         :rememberable, :validatable, authentication_keys: [:username]

  belongs_to :province, optional: true
  has_many :orders

  validates :province, presence: true, on: :shipping_address
  validates :shipping_street, :shipping_city, presence: true,
            length: { maximum: 255 }, on: :shipping_address
  validates :shipping_postal_code,
            format: { with: /\A[A-Z]\d[A-Z] \d[A-Z]\d\z/, message: "must look like R3C 0V8" },
            on: :shipping_address

  validates :username, presence: true, uniqueness: true,
                       format: { with: /\A[a-z0-9_]{3,30}\z/,
                                 message: "must be 3–30 lowercase letters, numbers, or underscores" }
end