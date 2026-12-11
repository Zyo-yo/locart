class AddShippingAddressesToCustomers < ActiveRecord::Migration[8.1]
  def up
    create_table :provinces do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.index :code, unique: true
    end

    add_reference :customers, :province, foreign_key: true
    add_column :customers, :shipping_street, :string
    add_column :customers, :shipping_city, :string
    add_column :customers, :shipping_postal_code, :string

    execute <<~SQL
      INSERT INTO provinces (code, name) VALUES
        ('AB', 'Alberta'), ('BC', 'British Columbia'), ('MB', 'Manitoba'),
        ('NB', 'New Brunswick'), ('NL', 'Newfoundland and Labrador'),
        ('NT', 'Northwest Territories'), ('NS', 'Nova Scotia'), ('NU', 'Nunavut'),
        ('ON', 'Ontario'), ('PE', 'Prince Edward Island'), ('QC', 'Quebec'),
        ('SK', 'Saskatchewan'), ('YT', 'Yukon')
    SQL
  end

  def down
    remove_column :customers, :shipping_postal_code
    remove_column :customers, :shipping_city
    remove_column :customers, :shipping_street
    remove_reference :customers, :province, foreign_key: true
    drop_table :provinces
  end
end
