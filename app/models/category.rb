class Category < ApplicationRecord
  has_many :ads, dependent: :nullify

  validates :name, presence: true, uniqueness: true

  # Для обратной совместимости - чтобы не сломать поиск
  def self.all_names
    pluck(:name)
  end

  # Для поиска по имени
  def self.find_by_name(name)
    find_by(name: name)
  end
end
