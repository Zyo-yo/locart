class CheckoutsController < ApplicationController
  before_action :authenticate_customer!

  def show
    load_checkout
    if @items.empty?
      redirect_to cart_path, alert: "Add a product before starting checkout."
      return
    end

    @checkout_token = session[:checkout_token] ||= SecureRandom.hex(24)
    @review_key = review_key if @quote
  end

  def create
    token = params[:checkout_token].to_s
    existing_order = current_customer.orders.find_by(checkout_token: token)
    if existing_order
      redirect_to order_path(existing_order), status: :see_other
      return
    end

    load_checkout
    if @items.empty? || !@quote || token.blank? || token != session[:checkout_token] ||
        params[:review_key] != review_key
      redirect_to checkout_path, alert: "Please review your current cart and shipping details before placing the order.",
                  status: :see_other
      return
    end

    Order.transaction do
      @quote.checkout_token = token
      @quote.save!
      @items.each do |product, quantity|
        @quote.order_items.create!(product_name: product.name, quantity: quantity,
                                   unit_price_cents: product.price_cents)
      end
    end

    session.delete(:cart)
    session.delete(:checkout_token)
    redirect_to order_path(@quote), notice: "Order placed.", status: :see_other
  rescue ActiveRecord::RecordNotUnique
    redirect_to order_path(current_customer.orders.find_by!(checkout_token: token)), status: :see_other
  end

  private

  def load_checkout
    cart = session[:cart] || {}
    @items = Product.where(id: cart.keys).order(:name, :id).map do |product|
      [product, cart.fetch(product.id.to_s)]
    end

    @subtotal_cents = @items.sum { |product, quantity| product.price_cents * quantity }
    @customer = current_customer
    @province = @customer.province
    @address_ready = [@customer.shipping_street, @customer.shipping_city,
                      @customer.shipping_postal_code, @province].all?(&:present?)
    return unless @address_ready

    gst, pst, hst = [@province.gst_rate, @province.pst_rate, @province.hst_rate].map do |rate|
      (@subtotal_cents * rate + 50_000) / 100_000
    end

    @quote = @customer.orders.build(
      shipping_street: @customer.shipping_street, shipping_city: @customer.shipping_city,
      shipping_postal_code: @customer.shipping_postal_code, shipping_province: @province.name,
      gst_rate: @province.gst_rate, pst_rate: @province.pst_rate, hst_rate: @province.hst_rate,
      subtotal_cents: @subtotal_cents, gst_cents: gst, pst_cents: pst, hst_cents: hst,
      total_cents: @subtotal_cents + gst + pst + hst
    )
  end

  def review_key
    products = @items.map { |product, quantity| [product.id, product.name, product.price_cents, quantity] }
    Digest::SHA256.hexdigest([@quote.attributes.except("checkout_token"), products].to_json)
  end
end
