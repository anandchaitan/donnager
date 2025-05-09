class AddBillingDetailsIntoCustomers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :billing_name, :string
    add_column :users, :billing_email, :string
    add_column :users, :billing_city, :string
    add_column :users, :billing_address_line1, :string
    add_column :users, :billing_zipcode, :string
    add_column :users, :billing_country, :string
    add_column :users, :billing_state, :string
    add_column :users, :stripe_customer_id, :string
  end
end
