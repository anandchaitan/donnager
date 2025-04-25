class AddErrorMessageIntoLeads < ActiveRecord::Migration[7.2]
  def change
    add_column :leads, :error_message, :string
  end
end
