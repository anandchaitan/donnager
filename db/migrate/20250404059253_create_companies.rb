class CreateCompanies < ActiveRecord::Migration[7.2]
  def change
    create_table :companies do |t|
      t.string :name
      t.string :website
      t.string :location
      t.references :industry, null: false, foreign_key: true
      t.references :key_problem, null: false, foreign_key: true
      t.references :personalization_tone, null: false, foreign_key: true
      t.references :custom_tone, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :personalization_intro, null: false, foreign_key: true
      t.timestamps
    end
  end
end
