ActiveAdmin.register Customer do
  actions :index, :show
  config.filters = false
  config.batch_actions = false
  config.sort_order = "created_at_desc"

  index download_links: false do
    id_column
    column :username
    column :email
    column("Joined", :created_at)
    column("Last sign-in", :last_login_at) do |customer|
      customer.last_login_at || "Not yet recorded"
    end
    actions
  end

  show do
    attributes_table do
      row :username
      row :email
      row("Joined") { |customer| customer.created_at }
      row("Last sign-in") { |customer| customer.last_login_at || "Not yet recorded" }
      row("Orders") { |customer| customer.orders.count }
    end

    panel "Recent orders" do
      table_for resource.orders.order(created_at: :desc, id: :desc).limit(10) do
        column("Order") { |order| link_to "Order ##{order.id}", admin_order_path(order) }
        column :created_at
        column :status
      end
    end

    active_admin_comments_for(resource)
  end
end
