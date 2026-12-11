require "test_helper"

class OrderVisibilityTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  self.fixture_table_names = []

  setup do
    @owner = Customer.create!(
      username: "order_owner", email: "order-owner@example.com", password: "test-only-password"
    )
    @other_customer = Customer.create!(
      username: "other_shopper", email: "other-shopper@example.com", password: "test-only-password"
    )
    @order = @owner.orders.create!(
      checkout_token: SecureRandom.hex(24),
      shipping_street: "100 Test Street", shipping_city: "Winnipeg",
      shipping_postal_code: "R3C 0V8", shipping_province: "Manitoba",
      gst_rate: 5000, pst_rate: 7000, hst_rate: 0,
      subtotal_cents: 1000, gst_cents: 50, pst_cents: 70, hst_cents: 0, total_cents: 1120
    )
  end

  test "order history lists the customer’s own order" do
    sign_in @owner

    get orders_path
    assert_response :success
    assert_select "a[href=?]", order_path(@order), count: 1
  end

  test "another customer cannot list, view, or pay for the order" do
    sign_in @other_customer

    get orders_path
    assert_response :success
    assert_select "a[href=?]", order_path(@order), count: 0

    get order_path(@order)
    assert_response :not_found

    post payment_order_path(@order)
    assert_response :not_found
  end

  test "guests must sign in to see an order" do
    get order_path(@order)
    assert_redirected_to new_customer_session_path
  end
end
