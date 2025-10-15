class AddFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :first_name, :string
    add_column :users, :last_name, :string
    add_column :users, :role, :integer, default: 0
    add_column :users, :active, :boolean, default: true
    add_column :users, :password_reset_token, :string
    add_column :users, :password_reset_sent_at, :datetime
    add_column :users, :last_login_at, :datetime
    add_column :users, :password_digest, :string

    add_index :users, :email, unique: true
    add_index :users, :password_reset_token, unique: true
    add_index :users, :role
    add_index :users, :active
  end
end
