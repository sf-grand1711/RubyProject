class Ad < ApplicationRecord
  belongs_to :user
    CATEGORIES = [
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

  scope :by_category, ->(category) { where(category: category) if category.present? }
  scope :by_price, ->(min, max) { where(price: min..max) }

  def deletable_by?(user)
    user == self.user
  end

  def increment_views
    update(views: views + 1)
  end

  def formatted_price
    if price.zero?
      "Бесплатно"
    else
      price
    end
  end
end
