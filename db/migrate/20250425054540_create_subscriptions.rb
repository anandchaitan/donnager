class CreateSubscriptions < ActiveRecord::Migration[7.2]
  def change
    create_table :subscriptions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :plan, null: false, foreign_key: true
      t.string :status
      t.datetime :start_date
      t.datetime :end_date
      t.string :billing_cycle
      t.integer :credits_remaining
      t.timestamps
    end
  end
end
