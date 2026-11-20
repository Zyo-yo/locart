class CartsController < ApplicationController
  def show
    @items = Product.where(id: cart.keys).order(:name).map do |product|
      [product, cart.fetch(product.id.to_s)]
    end
  end

  def create
    product = Product.find(params[:product_id])
    key = product.id.to_s
    cart[key] = cart.fetch(key, 0) + 1
    redirect_to cart_path, notice: "#{product.name} added to your cart.", status: :see_other
  end

  private

  def cart
    session[:cart] ||= {}
  end
end