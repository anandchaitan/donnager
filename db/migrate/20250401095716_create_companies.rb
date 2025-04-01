class CreateCompanies < ActiveRecord::Migration[7.2]
  def change
    create_table :companies do |t|
      t.string :name
      t.string :website
      t.string :location
      t.string :industry
      t.string :key_problem
      t.integer :personalizations_count
      t.integer :personalization_tone
      t.integer :custom_tone
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
