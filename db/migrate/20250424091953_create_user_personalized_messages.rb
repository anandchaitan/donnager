class CreateUserPersonalizedMessages < ActiveRecord::Migration[7.2]
  def change
    create_table :user_personalized_messages do |t|
      t.boolean :like_status, default: nil
      t.references :user, null: false, foreign_key: true
      t.references :personalization_message, null: false, foreign_key: true

      t.timestamps
    end
  end
end
