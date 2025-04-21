class CreatePersonalizationInstructions < ActiveRecord::Migration[7.2]
  def change
    create_table :personalization_instructions do |t|
      t.text :instructions

      t.timestamps
    end
  end
end
