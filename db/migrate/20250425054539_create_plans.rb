class CreatePlans < ActiveRecord::Migration[7.2]
  def change
    create_table :plans do |t|
      t.string :name
      t.decimal :monthly_price
      t.decimal :yearly_price
      t.integer :credits
      t.text :features
      t.boolean :default, default: false
      t.timestamps
    end
  end
end
