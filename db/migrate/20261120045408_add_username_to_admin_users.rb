class AddUsernameToAdminUsers < ActiveRecord::Migration[8.1]
  def up
    add_column :admin_users, :username, :string

    execute <<~SQL
      UPDATE admin_users
      SET username = 'admin-' || id::text
    SQL

    change_column_null :admin_users, :username, false
    add_index :admin_users, :username, unique: true
  end

  def down
    remove_column :admin_users, :username
  end
end
