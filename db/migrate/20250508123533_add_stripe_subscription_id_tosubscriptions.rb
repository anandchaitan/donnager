class AddStripeSubscriptionIdTosubscriptions < ActiveRecord::Migration[7.2]
  def change
    add_column :subscriptions, :stripe_subscription_id, :string
  end
end
