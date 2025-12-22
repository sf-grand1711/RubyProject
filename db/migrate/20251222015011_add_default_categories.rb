class AddDefaultCategories < ActiveRecord::Migration[8.0]
  def up
    default_categories = [
      "Недвижимость",
      "Авто",
      "Работа",
      "Услуги",
      "Электроника",
      "Дом и сад",
      "Мода и стиль",
      "Хобби и отдых",
      "Животные",
      "Бизнес"
    ]

    default_categories.each do |name|
      Category.find_or_create_by!(name: name)
    end
  end
end
