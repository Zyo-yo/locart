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
  end

  private

  def load_categories
    @categories = Category.order(:name)
  end

  def load_products(products)
    @products = products.order(:name, :id).page(params[:page]).per(12)
  end
end