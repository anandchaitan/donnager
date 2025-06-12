#pp/controllers/api/v1/users_controller.rb
class Api::V1::UsersController < ApplicationController
  before_action :authorize_request
      
  def update
    if params[:user][:delete_profile_image] == 'true'
      @current_user.profile_image.purge if @current_user.profile_image.attached?
    end

    if @current_user.update(user_params)
      render json: {
        message: 'User updated successfully',
        user: UserSerializer.new(@current_user),
        status_code: 200
      }, status: :ok
    else
      render json: { error: @current_user.errors.full_messages.join(', '), status_code: 400 }, status: :unprocessable_entity
    end
  end
  
  def show
    render json: {
      user: UserSerializer.new(@current_user),
      status_code: 200
    }, status: :ok
  end

  def remove_profile_image
    if @current_user.profile_image.attached?
      @current_user.profile_image.purge
      render json: { message: "Profile image deleted", status_code: 200 }, status: :ok
    else
      render json: { message: "No image found", status_code: 404 }, status: :not_found
    end
  end

  private
  
  def user_params
    params.require(:user).permit(:first_name, :last_name, :email, :profile_image)
  end   
end
