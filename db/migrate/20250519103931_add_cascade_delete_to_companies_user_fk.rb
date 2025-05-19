class AddCascadeDeleteToCompaniesUserFk < ActiveRecord::Migration[7.2]
  def change
    # Remove the existing foreign key constraint
    remove_foreign_key :companies, :users

    # Add the foreign key with ON DELETE CASCADE
    add_foreign_key :companies, :users, on_delete: :cascade
  end
end
