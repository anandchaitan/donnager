class CampaignSerializer < ActiveModel::Serializer
  attributes :id, 
             :user_id, 
             :name, 
             :status, 
             :created_at, 
             :updated_at
  has_many :leads
end
