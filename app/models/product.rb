class Product < ApplicationRecord
  has_many :product_categories, dependent: :destroy
  has_many :categories, through: :product_categories
  has_one_attached :image do |attachment|
    attachment.variant :thumbnail, resize_to_limit: [960, 720]
    attachment.variant :detail, resize_to_limit: [1400, 1400]
  end

  validates :name, presence: true, length: { maximum: 150 }
  validates :description, presence: true, length: { maximum: 5_000 }
  validates :price_cents, numericality: {
    only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 2_147_483_647
  }
  validate :validate_image

  private

  def validate_image
    return unless image.attached?

    unless %w[image/jpeg image/png image/webp].include?(image.blob.content_type)
      errors.add(:image, "must be a JPEG, PNG, or WebP")
    end

    if image.blob.byte_size > 5.megabytes
      errors.add(:image, "must be 5 MB or smaller")
    end
  end
end