module Api
  module V1
    class ContactsController < ApplicationController
      skip_before_action :verify_authenticity_token # For API-only, or use protect_from_forgery properly for CSRF.
      skip_before_action :authorize_request

      def create
        contact = ContactUs.new(contact_params)
        if contact.save
          ContactMailer.notify_admin(contact).deliver_later
          render json: { message: 'Thank you! We will get back to you soon.', status_code: 200 }, status: :created
        else
          render json: { errors: contact.errors.full_messages, status_code: 400 }, status: :unprocessable_entity
        end
      end

      private

      def contact_params
        params.require(:contact).permit(:name, :email, :phone, :subject, :message)
      end
    end
  end
end