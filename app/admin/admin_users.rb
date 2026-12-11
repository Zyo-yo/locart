ActiveAdmin.register AdminUser do
  actions :index, :show, :new, :create, :edit, :update
  config.filters = false
  config.batch_actions = false

  permit_params do
    fields = [:username, :email]
    fields += [:password, :password_confirmation] if action_name == "create"
    fields
  end

  index download_links: false do
    id_column
    column :username
    column :email
    column :created_at
    actions
  end

  show do
    attributes_table do
      row :username
      row :email
      row :created_at
      row :updated_at
    end
  end

  form do |f|
    f.semantic_errors
    f.inputs "Admin account" do
      f.input :username, hint: "Use lowercase letters, numbers, underscores, or hyphens."
      f.input :email
      if f.object.new_record?
        f.input :password, input_html: { autocomplete: "new-password" }
        f.input :password_confirmation, input_html: { autocomplete: "new-password" }
      end
    end
    f.actions
  end
end
