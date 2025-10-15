class AddAdditionalFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :phone, :string
    add_column :users, :cpf, :string
    add_column :users, :birth_date, :date
    add_column :users, :address, :json
    add_column :users, :occupation, :string
    add_column :users, :experience, :text
    add_column :users, :availability, :text
    add_column :users, :certificates, :text
  end
end
