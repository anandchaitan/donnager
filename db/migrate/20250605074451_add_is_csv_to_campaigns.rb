class AddIsCsvToCampaigns < ActiveRecord::Migration[7.2]
  def change
    add_column :campaigns, :is_csv, :boolean, default: false
  end
end
