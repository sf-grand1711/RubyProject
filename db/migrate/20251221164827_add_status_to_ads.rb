class AddStatusToAds < ActiveRecord::Migration[8.0]
  def change
    add_column :ads, :status, :integer, default: 0

    # Добавляем индекс для быстрого поиска по статусу
    add_index :ads, :status
    end
end
