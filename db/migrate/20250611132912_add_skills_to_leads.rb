class AddSkillsToLeads < ActiveRecord::Migration[7.2]
  def change
    add_column :leads, :skills, :jsonb
    add_column :leads, :educations, :jsonb
    add_column :leads, :recommendations, :jsonb
    add_column :leads, :post_6, :string
  end
end
