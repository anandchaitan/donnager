class AddLeadTrackingToCampaigns < ActiveRecord::Migration[7.2]
  def change
    add_column :campaigns, :total_leads, :integer, default: 0
    add_column :campaigns, :processed_leads, :integer, default: 0
    add_column :campaigns, :started_at, :datetime
  end
end
