class ChangeIndustryIdNullableInCompanies < ActiveRecord::Migration[7.2]
  def change
    change_column_null :companies, :industry_id, true
  end
end
