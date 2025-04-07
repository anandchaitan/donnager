class CreateCompaniesPriorityRankings < ActiveRecord::Migration[7.2]
  def change
    create_table :companies_priority_rankings do |t|
      t.references :company, null: false, foreign_key: true
      t.references :priority_ranking, null: false, foreign_key: true
      t.integer :weightage

      t.timestamps
    end
  end
end
