class CartContents
  attr_reader :items

  def initialize(quantities)
    @items = Product.where(id: quantities.keys).order(:name, :id).map do |product|
      [product, quantities.fetch(product.id.to_s)]
    end
  end

  def subtotal_cents
    items.sum { |product, quantity| product.price_cents * quantity }
  end
end
