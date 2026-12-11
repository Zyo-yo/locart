class StripeWebhooksController < ActionController::Base
  skip_forgery_protection only: :create

  def create
    secret = ENV["STRIPE_WEBHOOK_SECRET"]
    return head :service_unavailable if secret.blank?

    signature = request.headers["Stripe-Signature"]
    return head :bad_request if signature.blank?

    event = Stripe::Webhook.construct_event(request.raw_post, signature, secret)
    if !event.livemode && StripeOrderPayment::SETTLED_EVENTS.include?(event.type)
      session = event.data.object
      order = Order.find_by(stripe_checkout_session_id: session.id)
      StripeOrderPayment.new(order).confirm_payment(session) if order
    end
    head :ok
  rescue JSON::ParserError, Stripe::SignatureVerificationError
    head :bad_request
  end
end
