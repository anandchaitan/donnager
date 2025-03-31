class Api::V1::AuthController < ApplicationController
  skip_before_action :authorize_request, only: [:sign_up, :sign_in, :forgot_password]

  def sign_up
    user = User.new(user_params)
    if user.save
      token = JsonWebToken.encode(user_id: user.id)
      render json: { status: 201, message: "User created successfully", token: token, user: user }, status: :created
    else
      render json: { status: 422, message: "Validation failed", errors: user.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def sign_in
    user = User.find_by(email: params[:email])
    if user&.authenticate(params[:password])
      render json: { status: 200, message: "Login successful", user: user }, status: :ok
    else
      render json: { status: 401, message: "Invalid email or password", error: "Unauthorized" }, status: :unauthorized
    end
  end

  def forgot_password
    user = User.find_by(email: params[:email])
    if user
      new_password = SecureRandom.hex(6)
      user.update(password: new_password)
      render json: { status: 200, message: "A new password has been generated", new_password: new_password }, status: :ok
    else
      render json: { status: 404, message: "Email not found", error: "User not found" }, status: :not_found
    end
  end

  private

  def user_params
    params.permit(:email, :password, :password_confirmation)
  end
end
