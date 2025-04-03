class UserMailer < ApplicationMailer
  default from: 'no-reply@example.com'

  def verification_email(user)
    @user = user
    @verification_link = "http://localhost:3000?token=#{@user.verification_token}"
    mail(to: @user.email, subject: 'Verify Your Email')
  end

  def password_reset_email(user, reset_token)
    @user = user
    @reset_password_link = "http://localhost:3000/reset_password?token=#{reset_token}"
    mail(to: @user.email, subject: 'Reset Your Password')
  end
end