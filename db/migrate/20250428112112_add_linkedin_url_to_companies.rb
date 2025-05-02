class AddLinkedinUrlToCompanies < ActiveRecord::Migration[7.2]
	def change
		add_column :companies, :linkedin_url, :string
	end
end