class AddIsDefaultIntoIndustries < ActiveRecord::Migration[7.2]
  def change
    add_column :industries, :is_default, :boolean, default:false
  end
end
