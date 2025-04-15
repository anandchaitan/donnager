class CreatePersonalizationMessages < ActiveRecord::Migration[7.2]
  def change
    create_table :personalization_messages do |t|
      t.string :content
      t.references :lead, null: false, foreign_key: true

      t.timestamps
    end
  end
end
