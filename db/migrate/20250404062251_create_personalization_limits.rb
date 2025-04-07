class CreatePersonalizationLimits < ActiveRecord::Migration[7.2]
  def change
    create_table :personalization_limits do |t|
      t.string :name
      t.integer :character_limit
      t.references :personalization_intro, null: false, foreign_key: true
      t.references :company, null: true, foreign_key: true
      
      t.timestamps
    end
  end
end
