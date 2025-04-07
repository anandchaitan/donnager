class CreateCompaniesCustomTones < ActiveRecord::Migration[7.2]
  def change
    create_table :companies_custom_tones do |t|
      t.references :company, null: false, foreign_key: true
      t.references :custom_tone, null: false, foreign_key: true

      t.timestamps
    end
  end
end
