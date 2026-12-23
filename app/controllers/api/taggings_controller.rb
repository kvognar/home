class Api::TaggingsController < ApplicationController
  before_action :require_admin!

  def toggle_feature
    tagging = Tagging.find(params[:id])
    if tagging.update(featured: !tagging.featured)
      render json: { featured: tagging.featured }
    else
      render json: { error: tagging.errors.full_messages.to_sentence }, status: :unprocessable_entity
    end
  end

  private

  def tagging_params
    params.require(:tagging).permit(:featured)
  end
end
