class Ad < ApplicationRecord
  belongs_to :user
  belongs_to :category, optional: true

  has_one_attached :image_file

  attr_accessor :new_image_file, :remove_image_flag

  scope :by_category, ->(category_id) { where(category_id: category_id) if category_id.present? }
  scope :by_price, ->(min, max) { where(price: min..max) }
  scope :for_moderation, -> { where(status: :pending) }
  scope :approved, -> { where(status: :approved) }

  enum :status, { pending: 0, approved: 1, rejected: 2 }, default: :pending

  validate :validate_new_image_file, if: -> { new_image_file.present? }
  validate :validate_external_url, if: -> { image_url.present? && external_image_url? }

  # Callbacks
  after_create :process_uploaded_image, if: -> { new_image_file.present? }
  before_save :clean_external_url, if: -> { image_url_changed? && external_image_url? }

  def deletable_by?(user)
    user == self.user
  end

  def increment_views!(user = nil)
    return if user && (user == self.user || user.can_moderate?)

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

  def display_views
    views.to_i
  end

  def category_name
    category&.name
  end

  def external_image_url?
    image_url.present? && !image_url.start_with?("/rails/active_storage/")
  end

  def attach_image_file(file)
    return nil unless file.present?

    image_file.purge if image_file.attached?

    image_file.attach(file)

    if image_file.attached?
      blob = image_file.blob
      "/rails/active_storage/blobs/redirect/#{blob.signed_id}/#{blob.filename}"
    end
  end

  def remove_image!
    image_file.purge if image_file.attached?

    update_column(:image_url, nil) if persisted?
    self.image_url = nil
  end

  private

  def validate_new_image_file
    unless new_image_file.content_type.in?(%w[image/jpeg image/png image/gif image/webp])
      errors.add(:new_image_file, "должно быть изображением JPEG, PNG, GIF или WebP")
    end

    if new_image_file.size > 5.megabytes
      errors.add(:new_image_file, "слишком велико (максимум 5MB)")
    end
  end

  def validate_external_url
    begin
      uri = URI.parse(image_url)
      unless uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)
        errors.add(:image_url, "должен быть http или https ссылкой")
      end

      unless uri.host.present?
        errors.add(:image_url, "некорректный URL")
      end
    rescue URI::InvalidURIError
      errors.add(:image_url, "некорректный URL")
    end
  end

  def process_uploaded_image
    return unless new_image_file.present?

    image_file.attach(new_image_file)

    if image_file.attached?
      blob = image_file.blob
      url = "/rails/active_storage/blobs/redirect/#{blob.signed_id}/#{blob.filename}"
      update_column(:image_url, url)
    end
  end

  def clean_external_url
    return unless external_image_url?

    image_file.purge if image_file.attached?
  end
end
