require "test_helper"

class CheckoutFlowTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  self.fixture_table_names = []

  setup do
    @province = Province.find_or_initialize_by(code: "MB")
    @province.update!(name: "Manitoba", gst_rate: 5000, pst_rate: 7000, hst_rate: 0)
    @customer = Customer.create!(
      username: "checkout_test", email: "checkout-test@example.com",
      password: "test-only-password", province: @province,
      shipping_street: "100 Test Street", shipping_city: "Winnipeg",
      shipping_postal_code: "R3C 0V8"
    )
    @product = Product.create!(name: "Checkout test item", description: "Demo item", price_cents: 800)
  end

  test "customer places one order and later sees the original price and taxes" do
    sign_in @customer
    post cart_items_path(@product)
    assert_redirected_to cart_path

    get checkout_path
    assert_response :success
    assert_select "dd", text: "$8.96 CAD"
    submission = checkout_submission

    assert_difference("Order.count", 1) do
      post checkout_path, params: submission
    end
    order = @customer.orders.sole
    assert_redirected_to order_path(order)
    assert_equal [800, 40, 56, 896],
                 [order.subtotal_cents, order.gst_cents, order.pst_cents, order.total_cents]
    assert_equal 800, order.order_items.sole.unit_price_cents

    assert_no_difference("Order.count") do
      post checkout_path, params: submission
    end
    assert_redirected_to order_path(order)

    @product.update!(price_cents: 999)
    @province.update!(pst_rate: 8000)
    get order_path(order)
    assert_response :success
    assert_select "dd", text: "$8.96 CAD"

    get cart_path
    assert_select "p", text: "Your cart is empty."
  end

  test "price changes after review require the customer to review again" do
    sign_in @customer
    post cart_items_path(@product)
    get checkout_path
    submission = checkout_submission
    @product.update!(price_cents: 999)

    assert_no_difference("Order.count") do
      post checkout_path, params: submission
    end
    assert_redirected_to checkout_path
  end

  test "checkout requires a signed-in customer" do
    get checkout_path
    assert_redirected_to new_customer_session_path
  end

  private

  def checkout_submission
    %w[checkout_token review_key].to_h do |field|
      element = css_select("input[name='#{field}']").sole
      [field, element["value"]]
    end
  end
end
