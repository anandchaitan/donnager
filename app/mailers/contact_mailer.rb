# app/mailers/contact_mailer.rb
class ContactMailer < ApplicationMailer
  def notify_admin(contact)
    @contact = contact
    mail(to: 'contact@donnager.ai', subject: 'New Contact Us Submission')
  end
end