class UpdateCompaniesPriorityRankingsForeignKey < ActiveRecord::Migration[7.0]
  def change
    # Remove the old foreign key (if it exists)
    remove_foreign_key :companies_priority_rankings, :companies

    # Add the new one with ON DELETE CASCADE
    add_foreign_key :companies_priority_rankings, :companies, on_delete: :cascade
  end
end
