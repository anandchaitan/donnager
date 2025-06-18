class Campaign < ApplicationRecord
  belongs_to :user
  has_many :leads, dependent: :destroy
  has_many :csv_column_mappings, dependent: :destroy

  after_save :broadcast_completed_status, if: -> { saved_change_to_status? }

  def broadcast_completed_status
    CampaignChannel.broadcast_to(user, { status: 'completed', campaign_id: id, name: name })
  end

end
