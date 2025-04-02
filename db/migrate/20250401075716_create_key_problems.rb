class CreateKeyProblems < ActiveRecord::Migration[7.2]
  def change
    create_table :key_problems do |t|
      t.string :name
      t.references :industry, null: false, foreign_key: true

      t.timestamps
    end
  end
end
