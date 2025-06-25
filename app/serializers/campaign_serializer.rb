class CampaignSerializer < ActiveModel::Serializer
  attributes :id, 
             :user_id, 
             :name, 
             :status, 
             :created_at, 
             :updated_at,
             :error_count,
             :completed_count,
             :is_csv,
             :high_score_count,
             :medium_score_count,
             :low_score_count

  has_many :csv_column_mappings, serializer: CsvColumnMappingSerializer

  def error_count
    object.leads.where.not(error_message: nil).count
  end

  def completed_count
    object.leads.where(error_message: nil).count
  end

  def high_score_count
    20
  end
  
  def medium_score_count
    10
  end

  def low_score_count
    5
  end

end