class Api::V1::UsersController < ApplicationController
    before_action :authorize_request
      
    def update
      user = User.find(params[:id])
    
      if user.update(user_params)
        render json: {
          message: 'User updated successfully',
          user: UserSerializer.new(user),
          status_code: 200
        }, status: :ok
      else
        render json: { errors: user.errors.full_messages, status_code: 400 }, status: :bad_request
      end
    end       
  
    def show
      user = User.find(params[:id])
      
      render json: {
        user: UserSerializer.new(user),
        status_code: 200
      }, status: :ok
    end
  
    def destroy
      user = User.find(params[:id])
  
      if user.destroy
        render json: { message: 'User deleted successfully', status_code: 200 }, status: :ok
      else
        render json: { errors: user.errors.full_messages, status_code: 400 }, status: :bad_request
      end
    end
  
    private
  
    def user_params
      params.require(:user).permit(
        :first_name,
        :last_name,
        :profile_image,
        :email,
        :password,
        :is_onboarded
      )
    end
  end
  