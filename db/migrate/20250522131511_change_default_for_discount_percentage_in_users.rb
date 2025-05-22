class ChangeDefaultForDiscountPercentageInUsers < ActiveRecord::Migration[7.2]
  def change
    change_column_default :users, :discount_percentage, from: nil, to: 0
  end
end
