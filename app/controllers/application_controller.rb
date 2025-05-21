class ApplicationController < ActionController::API
  before_action :authorize_request
  before_action :update_last_activity

  def update_last_activity
    return unless @current_user
    # Only update if it's been more than X minutes to reduce DB writes
    if @current_user.last_activity_at.nil? || @current_user.last_activity_at < 5.minutes.ago
      @current_user.update_column(:last_activity_at, Time.current)
    end
  end
  
  def authorize_request
    header = request.headers['Authorization']
    token = header.split(' ').last if header

    if token.blank?
      render json: { error: 'Token missing' }, status: :unauthorized
      return
    end

    if BlacklistedToken.exists?(token: token)
      render json: { error: 'Token has been revoked' }, status: :unauthorized
      return
    end

    begin
      decoded = JsonWebToken.decode(token)
      if decoded.present?
        @current_user = User.find_by(id: decoded[:user_id])
        render json: { error: 'Unauthorized' }, status: :unauthorized unless @current_user
      else
        render json: { error: 'Invalid Token' }, status: :unauthorized
      end
      rescue JWT::DecodeError
        render json: { error: 'Invalid Token' }, status: :unauthorized
      end
  end

  def authorize_admin!
    unless @current_user&.role == 'admin'
      render json: {
        status_code: 403,
        error: 'Access denied. Admins only.'
      }, status: :forbidden
    end
  end

end