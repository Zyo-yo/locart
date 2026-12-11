class Province < ApplicationRecord
  TAX_TYPES = %i[gst pst hst].freeze

  has_many :customers, inverse_of: :province

  validates :code, format: { with: /\A[A-Z]{2}\z/ }, uniqueness: true
  validates :gst_rate, :pst_rate, :hst_rate, numericality: { only_integer: true, in: 0..100_000 }
  validates :name, presence: true, length: { maximum: 100 }
  validate :separate_or_harmonized_tax

  TAX_TYPES.each do |tax|
    define_method("#{tax}_percent") do
      public_send("#{tax}_rate")&.fdiv(1000)
    end

    define_method("#{tax}_percent=") do |value|
      percent = BigDecimal(value.to_s, exception: false)
      scaled = percent * 1000 if percent&.finite?
      rate = scaled.to_i if scaled && scaled.between?(0, 100_000) && scaled.frac.zero?
      public_send("#{tax}_rate=", rate)
    end
  end

  private

  def separate_or_harmonized_tax
    return unless hst_rate.to_i.positive? && (gst_rate.to_i.positive? || pst_rate.to_i.positive?)

    errors.add(:base, "Use HST or separate GST and PST/QST rates.")
  end
end
