class AdsController < ApplicationController
  skip_before_action :require_login, only: [ :index, :show ]
  before_action :set_ad, only: [ :show, :edit, :update, :destroy ]
  before_action :check_owner, only: [ :edit, :update, :destroy ]
  before_action :require_login, only: [ :my_ads ]

  def index
        @ads = Ad.approved
             .includes(:category)
             .by_category(params[:category_id])
             .order(created_at: :desc)
        if params[:category].present?
          category = Category.find_by(name: params[:category])
          @ads = @ads.where(category_id: category.id) if category
        end
        @categories = Category.all.order(:name)
  end

  def show
    unless @ad.approved? ||
           @ad.user == current_user ||
           current_user&.can_moderate?
      redirect_to ads_path, alert: "Объявление недоступно"
      return
    end

    @ad.increment_views!(current_user)
  end

  def new
    @ad = Ad.new
    @categories = Category.all.order(:name)
  end

  def create
    unless logged_in?
      redirect_to login_path, alert: "Войдите, чтобы создать объявление"
      return
    end

    @ad = current_user.ads.build(ad_params)
    @ad.status = :pending

    @ad.new_image_file = params[:new_image_file] if params[:new_image_file].present?

    if @ad.save
      redirect_to @ad, notice: "Объявление успешно создано и отправлено на модерацию!"
    else
      render :new
    end
  end

  def edit
    unless @ad.user == current_user
      redirect_to ads_path, alert: "Вы не можете редактировать это объявление"
    end
    @categories = Category.all.order(:name)
  end

  def update
    if @ad.user != current_user
      redirect_to ads_path, alert: "Вы не можете редактировать это объявление"
      return
    end

    if params[:ad][:remove_image] == "1"
      @ad.remove_image!
      params[:ad][:image_url] = nil
    end

    # 2. Обработка нового файла
    uploaded_file = params[:new_image_file]
    if uploaded_file.present?
      @ad.new_image_file = uploaded_file

      # Валидируем файл
      if @ad.valid?
        # Прикрепляем файл и получаем URL
        url = @ad.attach_image_file(uploaded_file)
        params[:ad][:image_url] = url if url
      else
        render :edit and return
      end
    end

    if @ad.update(ad_params)
      @ad.update(status: :pending) unless @ad.pending?
      redirect_to @ad, notice: "Объявление обновлено и отправлено на модерацию!"
    else
      render :edit
    end
  end

  def destroy
    if @ad.user != current_user && !current_user&.op?
      redirect_to ads_path, alert: "Вы не можете удалить это объявление"
      return
    end

    @ad.destroy
    redirect_to root_path, notice: "Объявление '#{@ad.title}' успешно удалено"
  end

  def my_ads
    @ads = current_user.ads
                       .includes(:category)
                       .by_category(params[:category_id])
                       .order(created_at: :desc)

    # Для поиска по имени категории
    if params[:category].present?
      category = Category.find_by(name: params[:category])
      @ads = @ads.where(category_id: category.id) if category
    end

    @categories = Category.all.order(:name)  # Все категории для фильтра

    render :my_ads
  end

  def set_ad
    @ad = Ad.find(params[:id])
  end

  def check_owner
    unless @ad.user == current_user
      redirect_to ads_path, alert: "У вас нет прав для этого действия"
    end
  end

  def ad_params
    params.require(:ad).permit(
      :title,
      :description,
      :price,
      :category_id,
      :contact_email,
      :contact_phone,
      :image_url
    )
  end
end
