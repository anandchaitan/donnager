class CreatePersonalizationIntros < ActiveRecord::Migration[7.2]
  def change
    create_table :personalization_intros do |t|
      t.string :name
      t.integer :count
      t.references :company, null: true

      t.timestamps
    end
  end
end
