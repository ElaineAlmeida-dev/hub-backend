class AddMissingFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :first_name, :string unless column_exists?(:users, :first_name)
    add_column :users, :last_name, :string unless column_exists?(:users, :last_name)
    add_column :users, :role, :integer, default: 0 unless column_exists?(:users, :role)
    add_column :users, :active, :boolean, default: true unless column_exists?(:users, :active)
    add_column :users, :password_reset_token, :string unless column_exists?(:users, :password_reset_token)
    add_column :users, :password_reset_sent_at, :datetime unless column_exists?(:users, :password_reset_sent_at)
    add_column :users, :last_login_at, :datetime unless column_exists?(:users, :last_login_at)
    add_column :users, :password_digest, :string unless column_exists?(:users, :password_digest)

    add_index :users, :email, unique: true unless index_exists?(:users, :email)
    add_index :users, :password_reset_token, unique: true unless index_exists?(:users, :password_reset_token)
    add_index :users, :role unless index_exists?(:users, :role)
    add_index :users, :active unless index_exists?(:users, :active)
  end
end