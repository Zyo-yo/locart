class Province < ApplicationRecord
  has_many :customers, inverse_of: :province

  validates :code, format: { with: /\A[A-Z]{2}\z/ }, uniqueness: true
  validates :gst_rate, :pst_rate, :hst_rate, numericality: { only_integer: true, in: 0..100_000 }
  validates :name, presence: true, length: { maximum: 100 }
end
