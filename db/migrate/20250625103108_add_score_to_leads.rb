class AddScoreToLeads < ActiveRecord::Migration[7.2]
  def change
    add_column :leads, :score, :integer
  end
end
