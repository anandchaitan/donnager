class CreateLeads < ActiveRecord::Migration[7.2]
  def change
    create_table :leads do |t|
      t.string :linkedin_url
      t.string :first_name
      t.string :last_name
      t.string :company
      t.string :designation
      t.string :title
      t.jsonb :experiences
      t.string :location
      t.string :headline
      t.references :campaign, null: false, foreign_key: true

      t.timestamps
    end
  end
end
