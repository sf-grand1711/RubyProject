class RemoveCategoryFromAds < ActiveRecord::Migration[8.0]
  def change
    remove_column :ads, :category, :string
  end
end
