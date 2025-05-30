class AddCanceledAtIntoSubscriptions < ActiveRecord::Migration[7.2]
  def change
    add_column :subscriptions, :canceled_at, :datetime
  end
end
