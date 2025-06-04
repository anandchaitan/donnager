class Api::V1::WebhooksController < ApplicationController
	skip_before_action :authorize_request, :update_last_activity

	def stripe
		payload = request.body.read
		sig_header = request.env['HTTP_STRIPE_SIGNATURE']
		endpoint_secret = ENV['STRIPE_WEBHOOK_SECRET']
		event = nil
		begin
			event = Stripe::Webhook.construct_event(
				payload, sig_header, endpoint_secret
			)
    rescue JSON::ParserError => e
      render json: { error: 'Invalid payload' }, status: 400 and return			
		rescue JSON::ParserError, Stripe::SignatureVerificationError
			return head :bad_request
		end
		case event.type
		when 'payment_intent.succeeded'
			handle_payment_intent_succeeded(event)
		when 'invoice.payment_succeeded'
			handle_yearly_subscription_invoice(event)
		when 'invoice.payment_failed'
			handle_invoice_payment_failed(event)
		when 'customer.subscription.deleted'
			handle_subscription_deleted(event)
		end
		head :ok
	end

	private

	def handle_subscription_deleted(event)
		user = User.find_by(id: event.data.object.metadata.user_id)
		return unless user
	
		local_subscription = user.subscriptions.find_by(stripe_subscription_id: event.data.object.id)
		return unless local_subscription
	
		# Update local subscription status
		local_subscription.update(status: 'canceled', canceled_at: Time.current)
	
		# Optionally: revoke user access, stop recurring credits, notify user, etc.
	end
	
	def handle_yearly_subscription_invoice(event)
		invoice = event.data.object
		user_id = invoice.parent.subscription_details.metadata.user_id
		plan_id = invoice.parent.subscription_details.metadata.plan_id
		subscription_id = invoice.parent.subscription_details.subscription
	
		user = User.find_by(id: user_id)
		plan = Plan.find_by(id: plan_id)
		return unless user && plan
		create_subscriptions_and_credit_broadcast(user, plan, subscription_id, 'yearly')
	end

	def handle_payment_intent_succeeded(event)
		intent = event.data.object
		user = User.find_by(id: intent.metadata.user_id)
		plan = Plan.find_by(id: intent.metadata.plan_id)
		subscription_id = intent&.metadata&.subscription_id
		return unless user && plan
		create_subscriptions_and_credit_broadcast(user, plan, subscription_id)
	
	rescue => e
		Rails.logger.error("[StripeWebhook] Error in handle_payment_intent: #{e.message}")
	end

	def handle_invoice_payment_failed(event)
		invoice = event.data.object	
		user = User.find_by(id: invoice.metadata["user_id"])
		subscription = user.subscriptions.find_by(stripe_subscription_id: invoice.subscription) if user
		return unless user && subscription
		# Your handling logic here
		subscription.update(status: 'failed')
	end	
	
	def create_subscriptions_and_credit_broadcast(user, plan, subscription_id, billing_cycle)
		user.subscriptions.update_all(status: 'inactive')
		Subscription.create!(
			user: user,
			plan: plan,
			billing_cycle: billing_cycle,
			status: 'active',
			start_date: Time.current,
			end_date: billing_cycle == 'yearly' ? 1.year.from_now : 1.month.from_now,
			credits_limit: plan.credits,
			stripe_subscription_id: subscription_id
		)	
		total_credits = user.credits_remaining + plan.credits
		user.update!(credits_remaining: total_credits, total_credits: total_credits)
		CreditsChannel.broadcast_to(user, { credits_remaining: user.credits_remaining,total_credits: user.total_credits, plan_id: plan.id })
	end
end