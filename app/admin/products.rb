ActiveAdmin.register Product do
  permit_params :name, :description, :price_cents, :image, category_ids: []
  config.filters = false

  index do
    id_column
    column :name
    column :price_cents
    column("Categories") { |product| product.categories.map(&:name).join(", ") }
    actions
  end

  show do
    attributes_table do
      row :name
      row :description
      row("Price (CAD)") { |product| number_to_currency(product.price_cents / 100.0) }
      row("Categories") { |product| product.categories.map(&:name).join(", ") }
      row("Product photo") do |product|
        image_tag(product.image.variant(:thumbnail), alt: product.name) if product.image.attached?
      end
    end

    active_admin_comments_for(resource)
  end

  form do |f|
    f.semantic_errors
    f.inputs "Product details" do
      f.input :name
      f.input :description
      f.input :price_cents, label: "Price in cents", hint: "Enter 1899 for $18.99."
      f.input :categories, as: :check_boxes, collection: Category.order(:name)
      f.input :image, as: :file, label: "Product photo",
        input_html: { accept: "image/jpeg,image/png,image/webp" },
        hint: "JPEG, PNG, or WebP, up to 5 MB. Leave blank to keep the current photo."
    end
    f.actions
  end
end