ActiveAdmin.register Order do
  actions :index, :show
  config.filters = false
  config.batch_actions = false
  config.sort_order = "created_at_desc"

  index download_links: false do
    id_column
    column :created_at
    column :status
    column("Total (CAD)") { |order| number_to_currency(order.total_cents / 100.0) }
    column :paid_at
    column :shipped_at
    actions
  end

  show do
    attributes_table do
      row("Customer") { |order| link_to order.customer.username, admin_customer_path(order.customer) }
      row :status
      row :created_at
      row :paid_at
      row :shipped_at
      row :stripe_payment_intent_id
      row :stripe_customer_id
      row("Total (CAD)") { |order| number_to_currency(order.total_cents / 100.0) }
    end

    active_admin_comments_for(resource)
  end

  action_item :ship, only: :show, if: proc { resource.status == "paid" } do
    button_to "Mark shipped", ship_admin_order_path(resource), method: :post
  end

  member_action :ship, method: :post do
    order = resource
    shipped = order.with_lock do
      if order.status == "paid"
        order.update!(status: "shipped", shipped_at: Time.current)
      end
    end

    if shipped
      redirect_to resource_path, notice: "Order marked shipped."
    else
      redirect_to resource_path, alert: "Only paid orders can be marked shipped."
    end
  end
end
