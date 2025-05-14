class AddRemainingCreditsIntoUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :credits_remaining, :integer, default: 0
    add_column :users, :total_credits, :integer
    rename_column :subscriptions, :credits_remaining, :credits_limit
  end
end
