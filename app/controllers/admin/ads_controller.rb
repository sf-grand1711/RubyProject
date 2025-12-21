module Admin
  class AdsController < ApplicationController
    before_action :require_moderator
    before_action :set_ad, only: [:show, :approve, :reject]

    # GET
    def index
      @ads_pending = Ad.for_moderation.order(created_at: :desc)
      @ads_recently_processed = Ad.where(status: [:approved, :rejected])
                                  .order(updated_at: :desc)
                                  .limit(20)
    end

    # GET
    def show
    end

    # POST
    def approve
      @ad.update(status: :approved)
      redirect_to moderate_path, notice: "Объявление одобрено и опубликовано!"
    end

    # POST
    def reject
      reason = params[:rejection_reason]
      @ad.update(
        status: :rejected,
      )
      redirect_to moderate_path, notice: "Объявление отклонено."
    end

    private

    def set_ad
      @ad = Ad.find(params[:id])
    end

    def require_moderator
      unless current_user&.can_moderate?
        redirect_to root_path, alert: "У вас нет прав для доступа к панели модерации"
      end
    end
  end
end
