class Api::V1::AuthController < ApplicationController
  require 'google-id-token'
  skip_before_action :authorize_request, only: [:sign_up, :verify_email, :sign_in, :resend_verification_email, :google, :microsoft]
  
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

  def google
    id_token = params[:id_token]
    aud = ENV['GOOGLE_CLIENT_ID']

    validator = GoogleIDToken::Validator.new

    begin
      payload = validator.check(id_token, aud)

      user = User.find_by(email: payload['email'].to_s.downcase)

      if user
        # Attach Google UID if not already present
        if user.google_uid.blank?
          user.update!(
            google_uid: payload['sub'],
            image_url: payload['picture']
          )
        end
      else
        # Create a new user if this email doesn't exist
        user = User.create!(
          email: payload['email'],
          full_name: payload['name'],
          google_uid: payload['sub'],
          image_url: payload['picture'],
          password: SecureRandom.hex(10)
        )
      end

      token = JsonWebToken.encode(user_id: user.id)
      render json: { token: token, user: ::UserSerializer.new(user), status_code: 200 }, status: :ok
    rescue GoogleIDToken::ValidationError => e
      render json: { success: false, error: "Invalid ID token: #{e.message}", status_code: 400 }, status: :unauthorized
    end
  end

  def microsoft
    id_token = params[:id_token]
    jwks_uri = URI("https://login.microsoftonline.com/common/discovery/v2.0/keys")

    # Step 1: Get Microsoft's public keys
    response = Net::HTTP.get(jwks_uri)
    keys = JSON.parse(response)["keys"]

    # Step 2: Decode token header to get kid
    header = JWT.decode(id_token, nil, false).last
    key_data = keys.find { |k| k["kid"] == header["kid"] }

    if key_data.nil?
      return render json: { error: "Invalid token: key not found" }, status: :unauthorized
    end

    # Step 3: Build public key
    public_key = OpenSSL::X509::Certificate.new(Base64.decode64(key_data["x5c"].first)).public_key

    # Step 4: Verify and decode token
    payload, = JWT.decode(id_token, public_key, true, {
      algorithm: "RS256",
      iss: "https://login.microsoftonline.com/common/v2.0",
      verify_iss: false,
      aud: ENV['MICROSOFT_CLIENT_ID'], # Must match your Azure app client ID
      verify_aud: true
    })

    # Find existing user by email
    user = User.find_by(email: payload['email'].to_s.downcase)

    if user
      # Update Microsoft UID if not present
      if user.microsoft_uid.blank?
        user.update!(
          microsoft_uid: payload['oid'] || payload['sub']
        )
      end
    else
      # Create user only if not exists
      user = User.create!(
        email: payload['email'],
        full_name: payload['name'] || payload['preferred_username'],
        microsoft_uid: payload['oid'] || payload['sub'],
        password: SecureRandom.hex(10)
      )
    end

    # Optional: Return JWT or session token
    token = JsonWebToken.encode(user_id: user.id)
    render json: { token: token, user: ::UserSerializer.new(user), status_code: 200 }, status: :ok
  rescue JWT::DecodeError => e
    render json: { error: "Invalid token: #{e.message}" }, status: :unauthorized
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

