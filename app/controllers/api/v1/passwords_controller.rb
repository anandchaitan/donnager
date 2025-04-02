class Api::V1::PasswordsController < ApplicationController
  skip_before_action :authorize_request

  def forgot_password
    user = User.find_by(email: params[:email])
  
    if user
      reset_token = SecureRandom.hex(10)
      user.update(reset_password_token: reset_token, reset_password_sent_at: Time.current)
      UserMailer.password_reset_email(user, reset_token).deliver_now
      render json: { message: 'Password reset link has been sent to your email.', status_code: 200 }, status: :ok
    else
      render json: { error: 'Email not found', status_code: 400 }, status: :not_found
    end
  end
  
  def check_reset_token
    user = User.find_by(reset_password_token: params[:token])
  
    if user && user.reset_password_sent_at.present? && user.reset_password_sent_at > 2.hours.ago
      render json: { message: 'Valid token', status_code: 200 }, status: :ok
    else
      render json: { error: 'Invalid or expired token', status_code: 400 }, status: :bad_request
    end
  end  

  def reset_password
    user = User.find_by(reset_password_token: params[:token])
  
    if user&.verify_reset_token!(params[:token])
      if user.update(password: params[:password])
        render json: { message: 'Password has been successfully reset.', status_code: 200 }, status: :ok
      else
        render json: { error: 'Password reset failed. Please try again.', status_code: 400 }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Invalid or expired token.', status_code: 400 }, status: :unprocessable_entity
    end
  end  
end
