class CreateUsers < ActiveRecord::Migration[7.2]
  def change
    create_table :users do |t|
      t.string :first_name
      t.string :last_name
      t.string :profile_image
      t.string :email
      t.string :password_digest
      t.string :reset_password_token
      t.datetime :reset_password_sent_at
      t.boolean :email_verified, default: false
      t.string :verification_token
      t.boolean :is_onboarded, default: false
      t.timestamps
    end
  end
end
