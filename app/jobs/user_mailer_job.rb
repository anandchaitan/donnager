class UserMailerJob < ApplicationJob
  queue_as :default

  def perform(user)
    UserMailer.with(user: user).verification_email.deliver_now
  end
end