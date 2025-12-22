class AddCategoryIdToAds < ActiveRecord::Migration[8.0]
  def change
    add_column :ads, :category_id, :integer
  end
end
