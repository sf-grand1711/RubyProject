class AdsController < ApplicationController
  skip_before_action :require_login, only: [ :index, :show ]
  before_action :set_ad, only: [ :show, :update, :destroy ]
  before_action :check_owner, only: [ :update, :destroy ]

  def index
        @ads = Ad.by_category(params[:category])
        @categories = Ad::CATEGORIES
  end

  def show
  end

  def new
    @ad = Ad.new
  end

  def create
    unless logged_in?
      redirect_to login_path, alert: "Войдите, чтобы создать объявление"
      return
    end

    @ad = current_user.ads.build(ad_params)

    if @ad.save
      redirect_to @ad, notice: "Объявление успешно создано!"
    else
      render :new
    end
  end

  def update
    if @ad.update(ad_params)
      redirect_to @ad, notice: "Объявление успешно обновлено!"
    else
      render :edit
    end
  end

  def destroy
    @ad.destroy
    redirect_to root_path, notice: "Объявление '#{@ad.title}' успешно удалено"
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
      :category,
      :contact_email,
      :contact_phone,
      :image_url,
      :views
    )
  end
end
