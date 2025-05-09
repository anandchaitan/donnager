class Api::V1::BillingDetailsController < ApplicationController
	include CsvMappingHelper
	before_action :authorize_request
	
	def create
		@current_user.update!(
			billing_name: params[:name],
			billing_email: params[:email],
			billing_address_line1: params[:address],
			billing_city: params[:city],
			billing_state: params[:state],
			billing_zipcode: params[:zipcode],
			billing_country: params[:country]
		)

		# Create Stripe customer
		customer = Stripe::Customer.create({
			email: @current_user.email,
			name: params[:name],
			address: {
				line1: params[:line1],
				city: params[:city],
				state: params[:state],
				country: params[:country]
			}
		})

		@current_user.update!(stripe_customer_id: customer.id)

		render json: { customer_id: customer.id, status_code: 200 }
	end


	def show
		# Retrieve the current user's billing details
		billing_details = {
		  name: @current_user.billing_name,
		  email: @current_user.billing_email,
		  address: @current_user.billing_address_line1,
		  city: @current_user.billing_city,
		  state: @current_user.billing_state,
		  zipcode: @current_user.billing_zipcode,
		  country: @current_user.billing_country,
		  stripe_customer_id: @current_user.stripe_customer_id,
		}	
		render json: { billing_details: billing_details, status_code: 200 }
	  end

end