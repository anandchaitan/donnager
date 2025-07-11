class AddMicrosoftUidToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :microsoft_uid, :string
  end
end
