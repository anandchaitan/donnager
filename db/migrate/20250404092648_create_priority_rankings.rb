class CreatePriorityRankings < ActiveRecord::Migration[7.2]
  def change
    create_table :priority_rankings do |t|
      t.string :name

      t.timestamps
    end
  end
end