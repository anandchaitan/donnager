class AddLinkedinProfileUrlToLeads < ActiveRecord::Migration[7.2]
  def change
    add_column :leads, :linkedin_profile_url, :string
  end
end
