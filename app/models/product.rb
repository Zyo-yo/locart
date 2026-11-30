class Product < ApplicationRecord
  has_many :product_categories, dependent: :destroy
  has_many :categories, through: :product_categories
  has_one_attached :image do |attachment|
    attachment.variant :thumbnail, resize_to_fill: [480, 360]
    attachment.variant :detail, resize_to_limit: [1000, 1000]
  end

  validates :name, :description, presence: true
  validates :price_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end