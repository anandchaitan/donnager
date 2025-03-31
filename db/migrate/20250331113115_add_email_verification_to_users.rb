class AddEmailVerificationToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :email_verified, :boolean
    add_column :users, :verification_token, :string
  end
end
