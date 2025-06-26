class Api::V1::Admin::AnalyticsController < ApplicationController
  before_action :authorize_request
  before_action :authorize_admin!

	def revenue_graph
	  @plan = Plan.find_by(name: "Free")
	  today = Date.today

	  case params[:range]
	  when 'week'
	    render_data(*generate_week_data(today), label: "LAST SEVEN DAYS")
	  when 'month'
	    render_data(*generate_month_data(today), label: today.strftime("%B").upcase + " - #{today.year}")
	  when 'last_month'
	    last_month = today.last_month
	    render_data(*generate_month_data(last_month), label: last_month.strftime("%B").upcase + " - #{last_month.year}")
	  when 'quarter'
	    render_data(*generate_quarter_data(today), label: "#{(today - 2.months).strftime('%B %Y').upcase} - #{today.strftime('%B %Y').upcase}")
	  when 'year'
	    render_data(*generate_year_data(today.year), label: "JANUARY #{today.year} - DECEMBER #{today.year}")
	  else
	    render json: { error: "Invalid range" }, status: :unprocessable_entity
	  end
	end

	def customer_composition_graph
	  @plan = Plan.find_by(name: "Free")
	  today = Date.today

	  # Determine the range based on the param
	  case params[:range]
	  when 'week'
	    range = today.beginning_of_week(:sunday)..today.end_of_week(:saturday)
	    label = "WEEK OF #{today.strftime('%B %d, %Y').upcase}"
	  when 'month'
	    range = today.beginning_of_month..today.end_of_month
	    label = today.strftime('%B - %Y').upcase
	  when 'year'
	    range = today.beginning_of_year..today.end_of_year
	    label = today.strftime('%Y')
	  else
	    return render json: { error: 'Invalid or missing range. Use week, month, or year.' }, status: :unprocessable_entity
	  end

	  # Subquery: Get latest subscription per user in that range
	  subquery = Subscription
	               .where(created_at: range)
	               .select('DISTINCT ON (user_id) *')
	               .order('user_id, created_at DESC')
	  subscriptions = Subscription.from(subquery, :subscriptions)

	  total_customers = subscriptions.count
	  paying_customers = subscriptions.where.not(plan_id: @plan.id).count
	  free_customers = total_customers - paying_customers

	  render json: {
	    data: {
	      total_customers: total_customers,
	      free_customers: free_customers,
	      paying_customers: paying_customers,
	      free_percentage: total_customers.zero? ? 0 : ((free_customers.to_f / total_customers) * 100).round,
	      paying_percentage: total_customers.zero? ? 0 : ((paying_customers.to_f / total_customers) * 100).round,
	      label: label
	    },
	    status_code: 200
	  }
	end

	def plan_breakdown_graph
	  free_plan = Plan.find_by(name: "Free")
	  today = Date.today

	  case params[:range]
	  when 'week'
	    range = today.beginning_of_week..today.end_of_week
	    label = format_week_range(range)
	    label_key = :week_range
	  when 'month'
	    range = today.beginning_of_month..today.end_of_month
	    label = today.strftime("%B - %Y").upcase
	    label_key = :month
	  when 'year'
	    range = today.beginning_of_year..today.end_of_year
	    label = today.year.to_s
	    label_key = :year
	  else
	    return render json: { error: "Invalid range. Use ?range=week, month, or year" }, status: :unprocessable_entity
	  end

	  data = plan_data_for_range(range, free_plan, label, label_key)

	  render json: {
	    data: data,
	    status_code: 200
	  }
	end

	def revenue_by_region_graph
	  free_plan = Plan.find_by(name: "Free")
	  country_filter = params[:range]&.strip&.downcase # Example: "india"

	  subscriptions = Subscription
	                    .includes(:plan, user: :company)
	                    .where.not(plan_id: free_plan.id)

	  country_data = Hash.new { |h, k| h[k] = 0 }

	  subscriptions.each do |subscription|
	    company = subscription.user&.company
	    next unless company.present?

	    country = company.location
	    next if country.blank?

	    country_downcased = country.downcase

	    # Filter by country if param is present
	    if country_filter.present? && country_downcased != country_filter
	      next
	    end

	    price = case subscription.billing_cycle
	            when "monthly" then subscription.plan&.monthly_price.to_f
	            when "yearly"  then subscription.plan&.yearly_price.to_f
	            else 0
	            end

	    country_data[country] += price
	  end

	  countries_array = country_data.map do |country, revenue|
	    {
	      country: country,
	      revenue: revenue.round(2)
	    }
	  end

	  total_revenue = countries_array.sum { |c| c[:revenue] }

	  render json: {
	    data: {
	      total_revenue: total_revenue.round(2),
	      countries: countries_array
	    },
	    status_code: 200
	  }
	end

	def top_countries_graph
		@plan = Plan.find_by(name: "Free")
	  subscriptions = Subscription
                    .includes(:plan, user: :company)
                    .where.not(plan_id: @plan.id)
                    .where.not(users: { id: nil })

	  country_data = {}

	  subscriptions.each do |subscription|
	    company = subscription.user&.company
	    next unless company.present?

	    country = company.location
	    next if country.blank?

	    revenue = case subscription.billing_cycle
	              when "monthly" then subscription.plan&.monthly_price.to_f
	              when "yearly"  then subscription.plan&.yearly_price.to_f
	              else 0
	              end

	    country_data[country] ||= { customers: 0, revenue: 0 }
	    country_data[country][:customers] += 1
	    country_data[country][:revenue] += revenue
	  end

	  top_countries = country_data
	                    .sort_by { |_country, data| -data[:customers] }
	                    .first(5)
	                    .map do |country, data|
	                      {
	                        country: country,
	                        customers: data[:customers],
	                        revenue: data[:revenue].round(2)
	                      }
	                    end

	  render json: { data: top_countries,status_code: 200 }
	end

	private

	def render_data(labels, data, total, label:)
	  render json: {
	    data: {
	      labels: labels,
	      data: data,
	      total: total,
	      month: label
	    },
	    status_code: 200
	  }
	end

	def generate_week_data(today)
	  start_of_week = today.beginning_of_week(:sunday)
	  end_of_week = today.end_of_week(:saturday)

	  labels = [""]
	  data = [nil]
	  total = 0

	  (start_of_week..end_of_week).each do |date|
	    label = date == today ? "#{date.strftime('%b - %d').upcase} (TODAY)" : date.strftime('%b - %d').upcase
	    labels << label

	    day_total = fetch_revenue(date.all_day)
	    data << day_total
	    total += day_total
	  end

	  [labels, data, total]
	end

	def generate_month_data(base_date)
	  start_of_month = base_date.beginning_of_month
	  end_of_month = base_date.end_of_month

	  labels = [""]
	  data = [nil]
	  total = 0
	  week_start = start_of_month
	  week_number = 1

	  while week_start <= end_of_month
	    week_end = [week_start + 6.days, end_of_month].min
	    labels << "WEEK #{week_number}"

	    week_total = fetch_revenue(week_start..week_end)
	    data << week_total
	    total += week_total

	    week_start = week_end + 1.day
	    week_number += 1
	  end

	  [labels, data, total]
	end

	def generate_quarter_data(today)
	  start_of_quarter = today.beginning_of_month - 2.months
	  labels = [""]
	  data = [nil]
	  total = 0

	  3.times do |i|
	    month_date = start_of_quarter + i.months
	    labels << "#{month_date.strftime('%B')} - #{month_date.year}"

	    month_total = fetch_revenue(month_date.beginning_of_month..month_date.end_of_month)
	    data << month_total
	    total += month_total
	  end

	  [labels, data, total]
	end

	def generate_year_data(year)
	  labels = [""]
	  data = [nil]
	  total = 0

	  (1..12).each do |month|
	    date = Date.new(year, month, 1)
	    labels << date.strftime('%b').upcase

	    month_total = fetch_revenue(date.beginning_of_month..date.end_of_month)
	    data << month_total
	    total += month_total
	  end

	  [labels, data, total]
	end

	def fetch_revenue(range)
	  subscriptions = Subscription
	                    .where(created_at: range)
	                    .where.not(plan_id: @plan.id)
	                    .includes(:plan)

	  subscriptions.sum do |sub|
	    sub.billing_cycle == "monthly" ? sub.plan&.monthly_price.to_f : sub.plan&.yearly_price.to_f
	  end
	end


	def plan_data_for_range(range, free_plan, label, label_key)
	  subs = Subscription.includes(:plan)
	                     .where(created_at: range)
	                     .where.not(plan_id: free_plan.id)

	  total = subs.count
	  monthly = subs.where(billing_cycle: "monthly")
	  yearly = subs.where(billing_cycle: "yearly")

	  monthly_total = monthly.count
	  yearly_total = yearly.count

	  {
	    total_subscriptions: total,
	    monthly_subscriptions: monthly_total,
	    yearly_subscriptions: yearly_total,
	    monthly_plans: plan_breakdown_(monthly, monthly_total),
	    yearly_plans: plan_breakdown_(yearly, yearly_total),
	    label_key => label
	  }
	end


	def plan_breakdown_(scope, total)
	  scope.group(:plan_id).count.map do |plan_id, count|
	    plan = Plan.find(plan_id)
	    {
	      name: plan.name,
	      count: count,
	      percentage: total.zero? ? 0 : ((count.to_f / total) * 100).round(2)
	    }
	  end
	end

	def format_week_range(range)
	  "#{range.first.strftime('%B %d')} - #{range.last.strftime('%B %d')}".upcase
	end

	def label_key(range)
	  case range
	  when Date.today.beginning_of_week..Date.today.end_of_week
	    :week_range
	  when Date.today.beginning_of_month..Date.today.end_of_month
	    :month
	  else
	    :year
	  end
	end

end
