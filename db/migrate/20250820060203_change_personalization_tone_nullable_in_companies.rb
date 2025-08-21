class ChangePersonalizationToneNullableInCompanies < ActiveRecord::Migration[7.2]
  def change
    change_column_null :companies, :personalization_tone_id, true
  end
end
