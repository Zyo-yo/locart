ActiveAdmin.register Province do
  actions :index, :edit, :update
  permit_params :gst_percent, :pst_percent, :hst_percent
  config.filters = false
  config.batch_actions = false
  config.sort_order = "name_asc"

  index download_links: false do
    customer_counts = Customer.group(:province_id).count

    column :name
    column :code
    column("GST", sortable: false) { |province| number_to_percentage(province.gst_percent, precision: 3, strip_insignificant_zeros: true) }
    column("PST / QST", sortable: false) { |province| number_to_percentage(province.pst_percent, precision: 3, strip_insignificant_zeros: true) }
    column("HST", sortable: false) { |province| number_to_percentage(province.hst_percent, precision: 3, strip_insignificant_zeros: true) }
    column("Customers with saved addresses", sortable: false) do |province|
      customer_counts.fetch(province.id, 0)
    end
    actions
  end

  form title: "Edit provincial tax rates" do |f|
    f.semantic_errors(*f.object.errors.attribute_names)
    f.inputs f.object.name do
      f.input :gst_percent, label: "GST (%)", as: :number,
              hint: "Use 0 when a tax does not apply.",
              input_html: { min: 0, max: 100, step: 0.001, required: true }
      f.input :pst_percent, label: "PST / QST (%)", as: :number,
              input_html: { min: 0, max: 100, step: 0.001, required: true }
      f.input :hst_percent, label: "HST (%)", as: :number,
              input_html: { min: 0, max: 100, step: 0.001, required: true }
    end
    f.actions
  end
end
