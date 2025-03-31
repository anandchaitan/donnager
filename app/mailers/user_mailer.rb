class UserMailer < ApplicationMailer
  default from: 'no-reply@example.com'

  def verification_email(user)
    @user = user
    @verification_link = "http://localhost:3000/api/v1/verify_email?token=#{@user.verification_token}"
    mail(to: @user.email, subject: 'Verify Your Email')
  end
end
