ActiveAdmin.register Province do
  actions :index
  config.filters = false
  config.batch_actions = false
  config.sort_order = "name_asc"

  index download_links: false do
    customer_counts = Customer.group(:province_id).count

    column :name
    column :code
    column("Customers with saved addresses", sortable: false) do |province|
      customer_counts.fetch(province.id, 0)
    end
  end
end
