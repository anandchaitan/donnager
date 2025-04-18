module CsvMappingHelper
  def create_csv_column_mappings(campaign, mappings_param)
    mappings = mappings_param.is_a?(String) ? JSON.parse(mappings_param) : mappings_param

    mapping_objs = mappings.map do |mapping|
      campaign.csv_column_mappings.build(
        csv_column_name: mapping["csv_column_name"],
        linkedin_field: mapping["linkedin_field"]
      )
    end

    if mapping_objs.all?(&:valid?)
      CsvColumnMapping.import mapping_objs
    else
      raise ActiveRecord::RecordInvalid, "Invalid column mappings"
    end
  end
end
