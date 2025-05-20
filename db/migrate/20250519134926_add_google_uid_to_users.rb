class AddGoogleUidToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :google_uid, :string
  end
end
