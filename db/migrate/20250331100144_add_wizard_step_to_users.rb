class AddWizardStepToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :wizard_step, :integer
  end
end
