class ApplicationController < ActionController::API
  before_action :authorize_request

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