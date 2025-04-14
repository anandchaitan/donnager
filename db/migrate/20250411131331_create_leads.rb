class CreateLeads < ActiveRecord::Migration[7.2]
  def change
    create_table :leads do |t|
      t.string :linkedin_url
      t.string :first_name
      t.string :last_name
      t.string :full_name
      t.string :headline
      t.string :location
      t.text :about

      t.string :email
      t.string :mobile


      t.jsonb :experiences


      t.string :company_name
      t.string :designation
      t.string :title
      
      t.references :campaign, null: false, foreign_key: true

      t.timestamps
    end
  end
end
