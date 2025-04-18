class CsvColumnMappingSerializer < ActiveModel::Serializer
  attributes :id,
              :campaign_id,
              :csv_column_name,
              :linkedin_field,
              :created_at,
              :updated_at
end