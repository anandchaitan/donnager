class Api::V1::AuthController < ApplicationController
  # before_action :authorize_request, except: [:sign_up, :verify_email, :sign_in, :forgot_password, :resend_verification_email]


  def sign_up
    user = User.new(user_params)
    if user.save
      UserMailer.verification_email(user).deliver_now
      render json: { message: 'User sign up successfully. Please verify your email.', status_code: 200 }, status: :created
    else
      render json: { errors: user.errors.full_messages, status_code: 400 }, status: :unprocessable_entity
    end
  end

  def verify_email
    user = User.find_by(verification_token: params[:token])
    if user&.verify_email!(params[:token])
      user.update(email_verified: true)
      render json: { message: 'Email verified successfully! You can now sign in.' , status_code: 200}, status: :ok
    else
      render json: { error: 'Invalid or expired verification link.', status_code: 400 }, status: :unprocessable_entity
    end
  end  

  def sign_in
    user = User.find_by(email: params[:email])
  
    if user&.authenticate(params[:password])
      if user.email_verified
        token = JsonWebToken.encode(user_id: user.id)
        render json: { token: token, user: ::UserSerializer.new(user), status_code: 200 }, status: :ok
      else
        render json: { error: 'Email is not verified. Please verify your email.', status_code: 400 }, status: :unauthorized
      end
    else
      render json: { error: 'Invalid email or password', status_code: 400 }, status: :unauthorized
    end
  end  
  
  def forgot_password
    user = User.find_by(email: params[:email])
    
    if user
      reset_token = SecureRandom.hex(10)
      user.update(reset_password_token: reset_token, reset_password_sent_at: Time.current)
      
      reset_password_url = "http://localhost:3000/resetPassword?token=#{reset_token}"
      UserMailer.password_reset_email(user, reset_password_url).deliver_now
      
      render json: { message: 'Password reset link has been sent to your email.', status_code: 200 }, status: :ok
    else
      render json: { error: 'Email not found', status_code: 400 }, status: :not_found
    end
  end

  def check_reset_token
    user = User.find_by(reset_password_token: params[:token])

    if user && user.reset_password_sent_at > 2.hours.ago
      render json: { message: 'Valid token', status_code: 200 }, status: :ok
    else
      render json: { error: 'Invalid or expired token', status_code: 400 }, status: :unprocessable_entity
    end
  end

  def reset_password
    user = User.find_by(reset_password_token: params[:token])

    if user && user.reset_password_sent_at > 2.hours.ago
      if user.update(password: params[:password], reset_password_token: nil)
        render json: { message: 'Password has been successfully reset.', status_code: 200 }, status: :ok
      else
        render json: { error: 'Password reset failed. Please try again.', status_code: 400 }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Invalid or expired token.', status_code: 400 }, status: :unprocessable_entity
    end
  end

  def resend_verification_email
    user = User.find_by(email: params[:email])

    if user
      if user.email_verified
        render json: { error: 'Email already verified', status_code: 400 }, status: :bad_request
      else
        user.update(verification_token: SecureRandom.hex(10))
        UserMailer.verification_email(user).deliver_now
        render json: { message: 'Verification email resent successfully. Please check your inbox.', status_code: 200 }, status: :ok
      end
    else
      render json: { error: 'Email not found', status_code: 404 }, status: :not_found
    end
  end

  private

  def user_params
    params.permit(:email, :password, :password_confirmation, :email_verified)
  end
end