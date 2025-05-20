class UpdateLeadsCampaignForeignKey < ActiveRecord::Migration[7.0]
  def change
    # Remove the existing foreign key
    remove_foreign_key :leads, :campaigns

    # Add it back with ON DELETE CASCADE
    add_foreign_key :leads, :campaigns, on_delete: :cascade
  end
end