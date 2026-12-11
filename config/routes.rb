Rails.application.routes.draw do
  devise_for :customers, controllers: { sessions: "customers/sessions" }
  resource :shipping_address, only: [:edit, :update]
  devise_for :admin_users, ActiveAdmin::Devise.config
  ActiveAdmin.routes(self)
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"


  #STORE FRONT 
  root "storefront#index"
  get "shop/search", to: "storefront#search", as: :shop_search
  get "shop/categories/:id", to: "storefront#category", as: :shop_category
  get "shop/products/:id", to: "storefront#show", as: :shop_product



  #CART
  get "cart", to: "carts#show", as: :cart
  get "checkout", to: "checkouts#show", as: :checkout
  post "checkout", to: "checkouts#create"
  resources :orders, only: [:index, :show] do
    post :payment, on: :member
  end
  post "stripe/webhook", to: "stripe_webhooks#create"
  post "cart/items/:product_id", to: "carts#create", as: :cart_items
  patch "cart/items/:product_id", to: "carts#update", as: :update_cart_item
  delete "cart/items/:product_id", to: "carts#destroy", as: :remove_cart_item

  get "about", to: "pages#show", defaults: { slug: "about" }, as: :about
  get "contact", to: "pages#show", defaults: { slug: "contact" }, as: :contact
end


