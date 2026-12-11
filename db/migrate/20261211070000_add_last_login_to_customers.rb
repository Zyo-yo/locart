class AddLastLoginToCustomers < ActiveRecord::Migration[8.1]
  def change
    add_column :customers, :last_login_at, :datetime
  end
end
