class AddOpenaiHitsCountIntoLeads < ActiveRecord::Migration[7.2]
  def change
    add_column :leads, :openai_hits_count, :integer, default: 0
  end
end
