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
  scope :for_moderation, -> { where(status: :pending) }
  scope :approved, -> { where(status: :approved) }

  enum :status, { pending: 0, approved: 1, rejected: 2 }, default: :pending

  def deletable_by?(user)
    user == self.user
  end

  def increment_views!
    curr_views = views.to_i
    update(views: curr_views + 1)
  end

  def formatted_price
    if price.zero?
      "Бесплатно"
    else
      price
    end
  end

  def approve!
    update(status: :approved)
  end

  def reject!
    update(status: :rejected)
  end

  def editable_by?(user)
    self.user == user
  end
end
