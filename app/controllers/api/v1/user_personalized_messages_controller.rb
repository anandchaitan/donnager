class Api::V1::UserPersonalizedMessagesController < ApplicationController
  before_action :authorize_request
  before_action :find_user_personalized_message, only: [:create]
  before_action :set_personalized_message, only: [:create,:update]

  def create

    if @user_personalized_message.present?
      if @user_personalized_message.update(like_status: params["like_status"])
        render json: { user_personalized_message: @user_personalized_message , status_code: 200 }, status: :ok
      else
        render json: @user_personalized_message.errors, status: :unprocessable_entity
      end
    else
      @user_personalized_message = UserPersonalizedMessage.new(like_status: params["like_status"],user_id: @current_user.id, personalization_message_id: @personalized_message.id)
      if @user_personalized_message.save
        render json: { user_personalized_message: @user_personalized_message , status_code: 200 }, status: :created
      else
        render json: @user_personalized_message.errors, status: :unprocessable_entity
      end
    end
  end

  def update
  	if @personalized_message.update(content: params["content"])
      render json: { personalized_message: PersonalizationMessageSerializer.new(@personalized_message), status_code: 200 }, status: :ok
    else
      render json: @personalized_message.errors, status: :unprocessable_entity
    end
  end

  private

  def set_personalization_message
    @personalization_message = PersonalizationMessage.joins(lead: { campaign: :user }).where(campaigns: { user_id: @current_user.id }).find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { message: 'Personalization Message not found.', status_code: 400 }, status: :not_found
  end

  def find_user_personalized_message
    @user_personalized_message = UserPersonalizedMessage.find_by(personalization_message_id: params[:id], user_id: @current_user.id)
  end

end

