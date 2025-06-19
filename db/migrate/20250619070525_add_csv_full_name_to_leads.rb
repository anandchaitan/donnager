class AddCsvFullNameToLeads < ActiveRecord::Migration[7.2]
  def change
    add_column :leads, :csv_full_name, :string
    add_column :leads, :csv_company_name, :string
    add_column :leads, :csv_email, :string
    add_column :leads, :csv_linkedin, :string
  end
end
