module AdsHelper
  def safe_image_url(ad)
    if ad.image_url.present?
      if ad.image_url.start_with?("/rails/active_storage/")
        "#{request.base_url}#{ad.image_url}"
      else
        ad.image_url
      end
    else
      # Заглушка
      "https://via.placeholder.com/600x400?text=Нет+изображения"
    end
  end

  def ad_image_tag(ad, options = {})
    options[:class] ||= "img-fluid"
    options[:alt] ||= ad.title
    options[:onerror] ||= "this.src='https://via.placeholder.com/600x400?text=Ошибка+загрузки'"

    image_tag(safe_image_url(ad), options)
  end
end
