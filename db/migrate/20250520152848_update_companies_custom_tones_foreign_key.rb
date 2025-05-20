class UpdateCompaniesCustomTonesForeignKey < ActiveRecord::Migration[7.0]
  def change
    # Remove existing foreign key
    remove_foreign_key :companies_custom_tones, :companies

    # Re-add it with ON DELETE CASCADE
    add_foreign_key :companies_custom_tones, :companies, on_delete: :cascade
  end
end
