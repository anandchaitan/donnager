class CreateCsvColumnMappings < ActiveRecord::Migration[7.2]
  def change
    create_table :csv_column_mappings do |t|
      t.string :csv_column_name
      t.string :linkedin_field
      t.references :campaign, null: false, foreign_key: true

      t.timestamps
    end
  end
end
