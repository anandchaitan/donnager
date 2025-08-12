class CreateSavedSearches < ActiveRecord::Migration[7.2]
  def change
    create_table :saved_searches do |t|
      t.string :name
      t.references :user, null: false, foreign_key: true
      t.jsonb :filters
      t.datetime :last_run_at
      t.integer :results_count

      t.timestamps
    end
  end
end
