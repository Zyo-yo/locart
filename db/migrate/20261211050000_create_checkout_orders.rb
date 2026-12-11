class CreateCheckoutOrders < ActiveRecord::Migration[8.1]
  RATES = {
    "AB" => [5000, 0, 0], "BC" => [5000, 7000, 0], "MB" => [5000, 7000, 0],
    "NB" => [0, 0, 15000], "NL" => [0, 0, 15000], "NS" => [0, 0, 14000],
    "NT" => [5000, 0, 0], "NU" => [5000, 0, 0], "ON" => [0, 0, 13000],
    "PE" => [0, 0, 15000], "QC" => [5000, 9975, 0], "SK" => [5000, 6000, 0],
    "YT" => [5000, 0, 0]
  }.freeze

  def up
    %i[gst_rate pst_rate hst_rate].each do |column|
      add_column :provinces, column, :integer, default: 0, null: false
    end

    RATES.each do |code, (gst, pst, hst)|
      execute <<~SQL
        UPDATE provinces SET gst_rate = #{gst}, pst_rate = #{pst}, hst_rate = #{hst}
        WHERE code = #{connection.quote(code)}
      SQL
    end

    create_table :orders do |t|
      t.references :customer, null: false, foreign_key: true
      t.string :checkout_token, null: false
      t.string :status, default: "pending", null: false
      t.string :shipping_street, :shipping_city, :shipping_postal_code, :shipping_province, null: false
      t.integer :gst_rate, :pst_rate, :hst_rate, null: false
      t.bigint :subtotal_cents, :gst_cents, :pst_cents, :hst_cents, :total_cents, null: false
      t.timestamps
      t.index :checkout_token, unique: true
    end

    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      t.string :product_name, null: false
      t.integer :quantity, null: false
      t.bigint :unit_price_cents, null: false
      t.timestamps
    end
  end

  def down
    drop_table :order_items
    drop_table :orders
    %i[gst_rate pst_rate hst_rate].each { |column| remove_column :provinces, column }
  end
end
