class CreateCompanies < ActiveRecord::Migration[7.2]
  def change
    create_table :companies do |t|
      t.string :name
      t.string :website
      t.string :location
      t.string :industry_key_problem
      t.string :personalization_count
      t.references :industry, null: false, foreign_key: true
      t.references :personalization_tone, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :personalization_intro, null: false, foreign_key: true
      t.timestamps
    end
  end
end
