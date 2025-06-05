class CampaignSerializer < ActiveModel::Serializer
  attributes :id, 
             :user_id, 
             :name, 
             :status, 
             :created_at, 
             :updated_at,
             :error_count,
             :completed_count,
             :is_csv

  has_many :leads
  has_many :csv_column_mappings, serializer: CsvColumnMappingSerializer

  def error_count
    object.leads.where.not(error_message: nil).count
  end

  def completed_count
    object.leads.where(error_message: nil).count
  end
end