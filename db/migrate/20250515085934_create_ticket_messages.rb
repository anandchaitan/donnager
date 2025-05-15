class CreateTicketMessages < ActiveRecord::Migration[7.2]
  def change
    create_table :ticket_messages do |t|
      t.text :message, null: false
      t.references :ticket, null: false, foreign_key: true
      t.references :sender, null: false, foreign_key: { to_table: :users }
      t.references :receiver, null: false, foreign_key: { to_table: :users }
      t.timestamps
    end
  end
end
