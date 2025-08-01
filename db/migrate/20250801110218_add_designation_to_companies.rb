class AddDesignationToCompanies < ActiveRecord::Migration[7.2]
  def change
    add_column :companies, :title, :string
  end
end
