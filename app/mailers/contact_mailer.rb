# app/mailers/contact_mailer.rb
class ContactMailer < ApplicationMailer
  def notify_admin(contact)
    @contact = contact
    mail(to: 'ancd.bcs@gmail.com', subject: 'New Contact Us Submission')
  end
end