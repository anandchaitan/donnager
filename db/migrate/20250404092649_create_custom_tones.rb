class CreateCustomTones < ActiveRecord::Migration[7.2]
  def change
    create_table :custom_tones do |t|
      t.string :name
      t.references :personalization_tone, null: false, foreign_key: true
      t.references :company, null: true, foreign_key: true

      t.timestamps
    end
  end
end
