class ChangeFeaturesToArrayInPlans < ActiveRecord::Migration[7.2]
  def up
    # Change from text to string array
    execute <<-SQL
      ALTER TABLE plans
      ALTER COLUMN features TYPE text[]
      USING string_to_array(features, ',');
    SQL
  end

  def down
    # Change back from array to text
    execute <<-SQL
      ALTER TABLE plans
      ALTER COLUMN features TYPE text
      USING array_to_string(features, ',');
    SQL
  end
end
