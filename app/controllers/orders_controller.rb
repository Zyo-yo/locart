class OrdersController < ApplicationController
  before_action :authenticate_customer!

  def index
    @orders = current_customer.orders.order(created_at: :desc, id: :desc)
  end

  def show
    @order = current_customer.orders.find(params[:id])
    return unless params[:payment] == "returned" && @order.status == "pending"

    StripeOrderPayment.new(@order).confirm_from_stripe
  rescue Stripe::StripeError => error
    log_stripe_error("confirm", @order, error)
    flash.now[:alert] = "Payment confirmation is temporarily unavailable. Check this order again shortly."
  end

  def payment
    order = current_customer.orders.find(params[:id])
    payment_url = StripeOrderPayment.new(order).checkout_url(
      success_url: order_url(order, payment: "returned"),
      cancel_url: order_url(order)
    )
    if payment_url
      redirect_to payment_url, allow_other_host: true, status: :see_other
    else
      redirect_to order_path(order), status: :see_other
    end
  rescue Stripe::StripeError => error
    log_stripe_error("start", order, error)
    redirect_to order_path(order), alert: "Stripe Checkout is temporarily unavailable.", status: :see_other
  end

  private

  def log_stripe_error(operation, order, error)
    Rails.logger.warn(
      "Stripe Checkout #{operation} failed order=#{order.id} " \
      "type=#{error.class.name} status=#{error.http_status.inspect} " \
      "code=#{error.code.inspect} param=#{error.respond_to?(:param) ? error.param.inspect : 'nil'} " \
      "request_id=#{error.respond_to?(:request_id) ? error.request_id.inspect : 'nil'}"
    )
  end
end
