class AddDiscountToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :discount_percentage, :integer
  end
end
