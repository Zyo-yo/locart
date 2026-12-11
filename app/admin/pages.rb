ActiveAdmin.register Page do
  actions :index, :show, :edit, :update
  permit_params :title, :body
  config.filters = false
  config.batch_actions = false

  index do
    column :title
    column :slug
    actions
  end

  form do |f|
    f.semantic_errors
    f.inputs "Page content" do
      f.input :title
      f.input :body, as: :text, input_html: { rows: 8 }
    end
    f.actions
  end
end