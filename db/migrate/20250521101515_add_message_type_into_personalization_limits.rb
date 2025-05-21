class AddMessageTypeIntoPersonalizationLimits < ActiveRecord::Migration[7.2]
  def change
    add_column :personalization_limits, :message_type, :string
    remove_column :personalization_limits, :character_limit, :integer
  end
end
