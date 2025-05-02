class CreateLinkedinProfiles < ActiveRecord::Migration[7.2]
	def change
		create_table :linkedin_profiles do |t|
		t.references :user, null: false, foreign_key: true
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
		t.bigint :campaign_id
		t.string :post_1
		t.string :post_2
		t.string :post_3
		t.string :post_4
		t.string :post_5
		t.string :error_message
		t.timestamps
		end
	end
end