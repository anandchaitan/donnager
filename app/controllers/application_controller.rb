class ApplicationController < ActionController::API
  before_action :authorize_request

  def authorize_request
    header = request.headers['Authorization']
    token = header.split(' ').last if header

    # Check if the token is missing
    if token.blank?
      render json: { error: 'Token missing' }, status: :unauthorized
      return
    end

    # Check if the token is blacklisted
    if BlacklistedToken.exists?(token: token)
      render json: { error: 'Token has been revoked' }, status: :unauthorized
      return
    end

    begin
      # Decode the token and extract user details
      decoded = JsonWebToken.decode(token)
      
      # Check if decoding was successful and user is found
      if decoded.present?
        @current_user = User.find_by(id: decoded[:user_id])

        if @current_user.nil?
          render json: { error: 'User not found' }, status: :unauthorized
          return
        end
      else
        render json: { error: 'Invalid Token' }, status: :unauthorized
        return
      end
    rescue JWT::DecodeError
      # In case the token is invalid or expired
      render json: { error: 'Invalid Token' }, status: :unauthorized
    rescue => e
      # Catch other potential errors and log them
      Rails.logger.error("Authorization Error: #{e.message}")
      render json: { error: 'Error processing token' }, status: :internal_server_error
    end
  end
end
