class AddStripePriceIdsToPlans < ActiveRecord::Migration[7.2]
  def change
    add_column :plans, :stripe_monthly_price_id, :string
    add_column :plans, :stripe_yearly_price_id, :string
  end
end
