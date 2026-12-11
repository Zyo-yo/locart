class StripeOrderPayment
  SETTLED_EVENTS = %w[checkout.session.completed checkout.session.async_payment_succeeded].freeze

  def self.enabled?
    ENV["STRIPE_SECRET_KEY"].to_s.start_with?("sk_test_", "rk_test_")
  end

  def initialize(order)
    @order = order
  end

  def checkout_url(success_url:, cancel_url:)
    return unless self.class.enabled?

    @order.with_lock do
      return unless @order.status == "pending" && @order.total_cents.positive?

      previous = stored_session
      return previous.url if previous&.status == "open"

      if previous&.status == "complete"
        confirm_payment(previous)
        return
      end

      payload = {
        mode: "payment",
        client_reference_id: @order.id.to_s,
        customer_email: @order.customer.email,
        customer_creation: "always",
        success_url: success_url,
        cancel_url: cancel_url,
        line_items: [{
          quantity: 1,
          price_data: {
            currency: "cad",
            unit_amount: @order.total_cents,
            product_data: { name: "Locart order ##{@order.id}" }
          }
        }]
      }
      fingerprint = Digest::SHA256.hexdigest(payload.to_json)
      attempt = previous&.id || "initial"
      key = "locart-order-#{@order.checkout_token}-#{attempt}-#{fingerprint}"
      session = Stripe::Checkout::Session.create(payload, stripe_options.merge(idempotency_key: key))
      @order.update!(stripe_checkout_session_id: session.id)
      session.url
    end
  end

  def confirm_from_stripe
    return unless self.class.enabled?

    session = stored_session
    confirm_payment(session) if session
  end

  def confirm_payment(session)
    return false unless session.livemode == false && session.payment_status == "paid" &&
                        session.currency == "cad" && session.amount_total == @order.total_cents &&
                        session.client_reference_id == @order.id.to_s &&
                        session.payment_intent.present? && session.customer.present?

    @order.with_lock do
      return false unless session.id == @order.stripe_checkout_session_id
      return true if @order.status.in?(%w[paid shipped])

      @order.update!(
        status: "paid", paid_at: Time.current, stripe_payment_intent_id: session.payment_intent,
        stripe_customer_id: session.customer
      )
      true
    end
  end

  private

  def stored_session
    if @order.stripe_checkout_session_id.present?
      Stripe::Checkout::Session.retrieve(@order.stripe_checkout_session_id, stripe_options)
    end
  end

  def stripe_options
    { api_key: ENV.fetch("STRIPE_SECRET_KEY") }
  end
end
