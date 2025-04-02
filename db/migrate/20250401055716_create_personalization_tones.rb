class CreatePersonalizationTones < ActiveRecord::Migration[7.2]
  def change
    create_table :personalization_tones do |t|
      t.string :name

      t.timestamps
    end
  end
end