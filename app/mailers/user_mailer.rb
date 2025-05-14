class UserMailer < ApplicationMailer
  default from: 'anuragyuvasoft297@gmail.com'

  def verification_email(user)
    @user = user
    @verification_link = "http://44.199.20.187?token=#{@user.verification_token}"
    mail(to: @user.email, subject: 'Verify Your Email')
  end

  def password_reset_email(user, reset_token)
    @user = user
    @reset_password_link = "http://44.199.20.187/resetPassword?token=#{reset_token}"
    mail(to: @user.email, subject: 'Reset Your Password')
  end
end
