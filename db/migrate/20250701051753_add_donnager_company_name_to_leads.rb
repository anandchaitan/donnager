class AddDonnagerCompanyNameToLeads < ActiveRecord::Migration[7.2]
  def change
    add_column :leads, :donnager_company_name, :string
  end
end
