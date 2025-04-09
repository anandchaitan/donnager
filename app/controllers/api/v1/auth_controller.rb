class Api::V1::AuthController < ApplicationController
  skip_before_action :authorize_request, only: [:sign_up, :verify_email, :sign_in, :resend_verification_email]

  def sign_up
    @user = User.new(user_params)
    if @user.save
      UserMailer.verification_email(@user).deliver_now
      render json: { message: 'User signed up successfully. Please verify your email.', status_code: 200 }, status: :created
    else
      render json: { error: @user.errors.full_messages.join(', '), status_code: 400 }, status: :bad_request
    end
  end

  def verify_email
    @user = User.find_by(verification_token: params[:token])
    if @user&.verify_email!(params[:token])
      @user.update(email_verified: true, verification_token: nil)
      render json: { message: 'Email verified successfully! You can now sign in.', status_code: 200 }, status: :ok
    else
      render json: { error: 'Invalid or expired verification link.', status_code: 400 }, status: :bad_request
    end
  end  

  def sign_in
    user = User.find_by(email: params[:email])
    if user&.authenticate(params[:password])
      if user.email_verified
        token = JsonWebToken.encode(user_id: user.id)
        render json: { token: token, user: ::UserSerializer.new(user), status_code: 200 }, status: :ok
      else
        render json: { error: 'Email is not verified. Please verify your email.', status_code: 400 }, status: :bad_request
      end
    else
      render json: { error: 'Invalid email or password', status_code: 400 }, status: :bad_request
    end
  end  

  def resend_verification_email
    @user = User.find_by(email: params[:email])

    if @user
      if @user.email_verified
        render json: { message: 'Email already verified.', status_code: 400 }, status: :bad_request
      else
        @user.update(verification_token: SecureRandom.hex(10))
        UserMailer.verification_email(@user).deliver_now
        render json: { message: 'Verification email resent successfully. Please check your inbox.', status_code: 200 }, status: :ok
      end
    else
      render json: { error: 'Email not found', status_code: 400 }, status: :bad_request
    end
  end

  def logout
    token = request.headers['Authorization']&.split(' ')&.last

    if token.present?
      BlacklistedToken.create!(token: token)
      render json: { message: 'Logged out successfully.', status_code: 200 }, status: :ok
    else
      render json: { error: 'Token missing.', status_code: 400 }, status: :bad_request
    end
  end

  private

  def user_params
    params.permit(:email, :password, :password_confirmation, :email_verified)
  end
end
