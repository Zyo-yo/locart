class CartsController < ApplicationController
  def show
    @categories = Category.order(:name)
    @items = Product.where(id: cart.keys).order(:name).map do |product|
      [product, cart.fetch(product.id.to_s)]
    end
    @subtotal_cents = @items.sum { |product, quantity| product.price_cents * quantity }
  end

  def create
    product = Product.find(params[:product_id])
    key = product.id.to_s
        if cart.fetch(key, 0) >= 99
            redirect_to cart_path, alert: "You can add up to 99 of this item.", status: :see_other
        return
    end

    cart[key] = cart.fetch(key, 0) + 1
    redirect_to cart_path, notice: "#{product.name} added to your cart.", status: :see_other
  end

    def update
    key = params[:product_id].to_s
    quantity = Integer(params[:quantity].to_s, 10, exception: false)

    if !cart.key?(key)
      redirect_to cart_path, alert: "That product is no longer in your cart.", status: :see_other
    elsif !quantity&.between?(1, 99)
      redirect_to cart_path, alert: "Enter a whole number from 1 to 99.", status: :see_other
    else
      cart[key] = quantity
      redirect_to cart_path, notice: "Quantity updated.", status: :see_other
    end
  end

  def destroy
    cart.delete(params[:product_id].to_s)
    redirect_to cart_path, notice: "Item removed from your cart.", status: :see_other
  end


  private

  def cart
    session[:cart] ||= {}
  end
end