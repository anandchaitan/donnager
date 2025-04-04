class CreatePriorityRankings < ActiveRecord::Migration[7.2]
  def change
    create_table :priority_rankings do |t|
      t.references :company, null: false, foreign_key: true
      t.string :name
      t.integer :weightage

      t.timestamps
    end
  end
end
