class AddPost1IntoLeads < ActiveRecord::Migration[7.2]
  def change
    add_column :leads, :post_1, :string
    add_column :leads, :post_2, :string
    add_column :leads, :post_3, :string
    add_column :leads, :post_4, :string
    add_column :leads, :post_5, :string
  end
end
