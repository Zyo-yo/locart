# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
catalog = {
  "Coffee & Pantry" => {
    products: {
      "Breakfast Blend" => "A smooth coffee blend with cocoa and toasted nut notes.",
      "Red River Roast" => "A dark roast with a rich, bittersweet finish.",
      "Prairie Breakfast Tea" => "A full-bodied black tea that pairs well with milk.",
      "Mint Meadow Tea" => "A caffeine-free peppermint tea with a clean finish.",
      "Wild Berry Granola" => "Toasted oats with dried berries and maple sweetness."
    },
    variants: ["100 g", "150 g", "200 g", "250 g", "300 g"],
    base_price: 800
  },
  "Home Goods" => {
    products: {
      "Morning Mug" => "A ceramic mug with a wide handle for everyday use.",
      "Prairie Bud Vase" => "A narrow-neck ceramic vase for a small arrangement.",
      "Market Trinket Dish" => "A shallow dish for keys, rings, or loose change.",
      "Riverbend Planter" => "A ceramic pot sized for a small indoor plant.",
      "Kitchen Spoon Rest" => "A glazed ceramic rest that keeps counters clean while cooking."
    },
    variants: ["Cream", "Sage", "Slate", "Clay", "Forest"],
    base_price: 1600
  },
  "Accessories" => {
    products: {
      "Exchange Market Tote" => "A reusable canvas tote with reinforced handles.",
      "Forks Zip Pouch" => "A compact zip pouch for cables, cards, or small essentials.",
      "Assiniboine Key Strap" => "A fabric wrist strap with a metal key ring.",
      "Prairie Trail Cap" => "An adjustable cotton cap with a curved brim.",
      "Winnipeg Weekender Pack" => "A lightweight drawstring bag for day trips."
    },
    variants: ["Black", "Natural", "Olive", "Navy", "Rust"],
    base_price: 1200
  },
  "Art & Stationery" => {
    products: {
      "Golden Boy Print" => "An illustrated print of the figure atop the Manitoba Legislative Building.",
      "Exchange District Print" => "An illustration of Winnipeg’s historic brick storefronts.",
      "Red River Map Print" => "A map illustration tracing the Red River through Winnipeg.",
      "Assiniboine Park Print" => "A landscape illustration inspired by the park’s walking paths.",
      "Prairie Skyline Print" => "An illustrated skyline framed by open prairie skies."
    },
    variants: ["4 × 6 in", "5 × 7 in", "8 × 10 in", "11 × 14 in", "12 × 16 in"],
    base_price: 1000
  }
}

ActiveRecord::Base.transaction do
  catalog.each do |category_name, collection|
    category = Category.find_or_create_by!(name: category_name)

    collection.fetch(:products).each do |name, description|
      collection.fetch(:variants).each_with_index do |variant, index|
        product = Product.find_or_initialize_by(name: "#{name} — #{variant}")

        if product.new_record?
          product.description = "#{description} Option: #{variant}."
          product.price_cents = collection.fetch(:base_price) + (index * 200)
          product.save!
        end

        ProductCategory.find_or_create_by!(product: product, category: category)
      end
    end
  end
end

puts "Catalog ready. #{Product.count} products across #{Category.count} categories."

Page.find_or_create_by!(slug: "about") do |page|
  page.title = "About Locart"
  page.body = "Locart is a Winnipeg storefront for discovering goods from Manitoba makers."
end

Page.find_or_create_by!(slug: "contact") do |page|
  page.title = "Contact Locart"
  page.body = "Have a question about a product or local pickup? This page will list our customer support details when the store launches."
end

# Set these environment variables to provision a local admin on a fresh database.
if Rails.env.development? && ENV["LOCART_ADMIN_PASSWORD"].present?
  AdminUser.find_or_create_by!(username: ENV.fetch("LOCART_ADMIN_USERNAME")) do |admin|
    admin.email = ENV.fetch("LOCART_ADMIN_EMAIL")
    admin.password = ENV.fetch("LOCART_ADMIN_PASSWORD")
  end
end
