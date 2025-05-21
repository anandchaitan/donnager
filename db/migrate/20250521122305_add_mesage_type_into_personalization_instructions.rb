class AddMesageTypeIntoPersonalizationInstructions < ActiveRecord::Migration[7.2]
  def change
    add_column :personalization_instructions, :message_type, :string
  end
end
