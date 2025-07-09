class Api::V1::AuthController < ApplicationController
  require 'google-id-token'
  skip_before_action :authorize_request, only: [:sign_up, :verify_email, :sign_in, :resend_verification_email]
  
  def sign_up
    @user = User.new(user_params)
    if @user.save
      UserMailer.verification_email(@user).deliver_now #TODO code refactor
      render json: { message: 'User signed up successfully. Please verify your email.', status_code: 200 }, status: :created
    else
      render json: { error: @user.errors.full_messages.join(', '), status_code: 400 }, status: :bad_request
    end
  end

  def verify_email
    @user = User.find_by(verification_token: params[:token])
    if @user&.verify_email!(params[:token])
      render json: { message: 'Email verified successfully! You can now sign in.', status_code: 200 }, status: :ok
    else
      render json: { error: 'Invalid or expired verification link.', status_code: 400 }, status: :bad_request
    end
  end  

  def sign_in
    user = User.find_by(email: params[:email]&.downcase)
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

  def google_login
    validator = GoogleIDToken::Validator.new
    id_token = params[:id_token]

    payload = validator.check(id_token, ENV['GOOGLE_CLIENT_ID'])

    email = payload['email']
    name = payload['name']
    google_uid = payload['sub']

    user = User.find_or_create_by(email: email) do |u|
      u.name = name
      u.google_uid = google_uid
      u.password = SecureRandom.hex(10) # if you require a password
    end
    
    UserMailer.welcome_email(user).deliver_later if user.created_at == user.updated_at

    token = JsonWebToken.encode(user_id: user.id)

    render json: {
      token: token,
      user: {
        id: user.id,
        email: user.email,
        name: user.name
      },
      status_code: 200
    }
  rescue => e
    render json: { error: "Google Login Failed: #{e.message}" }, status: :unauthorized
  end

  def microsoft_login
    id_token = params[:id_token]

    payload = validate_microsoft_id_token(id_token)

    unless payload
      return render json: { error: "Invalid Microsoft token", status_code: 401 }, status: :unauthorized
    end

    email = payload["preferred_username"] || payload["email"]
    name = payload["name"]
    microsoft_uid = payload["oid"]

    user = User.find_or_create_by(email: email) do |u|
      u.name = name
      u.microsoft_uid = microsoft_uid
      u.password = SecureRandom.hex(10) # In case password is required
    end

    token = JsonWebToken.encode(user_id: user.id)

    render json: {
      token: token,
      user: ::UserSerializer.new(user),
      status_code: 200
    }, status: :ok
  end

  def failure
    render json: { error: "Authentication failed" }, status: :unauthorized
  end

  private

  def user_params
    params.permit(:email, :password, :password_confirmation, :email_verified, :first_name, :last_name)
  end

  def validate_microsoft_id_token(id_token)
    jwks_uri = URI("https://login.microsoftonline.com/common/discovery/v2.0/keys")
    jwks_response = Net::HTTP.get(jwks_uri)
    jwks_keys = JSON.parse(jwks_response)["keys"]

    JWT.decode(id_token, nil, true,
      algorithms: ["RS256"],
      jwks: { keys: jwks_keys }
    ).first
  rescue JWT::DecodeError => e
    Rails.logger.error "Microsoft token decode failed: #{e.message}"
    nil
  end

end

