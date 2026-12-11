class StorefrontController < ApplicationController
  before_action :load_categories

  def index
    @heading = "Shop Manitoba-made goods"
    load_products(Product.all)
  end

  def category
    @category = Category.find(params[:id])
    @heading = @category.name
    load_products(@category.products)
    render :index
  end

  def search
    @query = params[:q].to_s.strip
    @category = Category.find(params[:category_id]) if params[:category_id].present?
    @heading = "Search results"

    products = @category ? @category.products : Product.all
    if @query.present?
      keyword = "%#{Product.sanitize_sql_like(@query)}%"
      products = products.where("name ILIKE :term OR description ILIKE :term", term: keyword)
    end

    load_products(products)
    render :index
  end

  def show
    @product = Product.find(params[:id])
    @product_categories = @product.categories.order(:name).to_a
    @breadcrumb_category = @product_categories.find { |category| category.id.to_s == params[:category_id] } ||
                           @product_categories.first
  end

  private

  def load_categories
    @categories = Category.order(:name)
  end

  def load_products(products)
    @product_filter = params[:filter].presence_in(%w[new updated])
    cutoff = 3.days.ago

    products = case @product_filter
    when "new"
      products.where(created_at: cutoff..)
    when "updated"
      products.where(created_at: ...cutoff, updated_at: cutoff..)
    else
      products
    end

    @products = products.with_attached_image.order(:name, :id).page(params[:page]).per(12)
  end
end