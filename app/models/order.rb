class Order < ApplicationRecord
  belongs_to :customer
  has_many :order_items, dependent: :destroy

  validates :checkout_token, :shipping_street, :shipping_city,
            :shipping_postal_code, :shipping_province, presence: true
  validates :status, inclusion: { in: %w[pending paid shipped] }
  validates :gst_rate, :pst_rate, :hst_rate, :subtotal_cents, :gst_cents,
            :pst_cents, :hst_cents, :total_cents,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  def tax_lines
    [
      ["GST", gst_rate, gst_cents],
      ["PST/QST", pst_rate, pst_cents],
      ["HST", hst_rate, hst_cents]
    ].select { |_, rate, _| rate.positive? }
  end
end
