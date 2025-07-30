class Api::V1::Admin::PerformanceController < ApplicationController
    before_action :authorize_request
    before_action :authorize_admin!
  
    def personalization_performance_graph
			range_type = params[:range] || 'weekly'
			today = Date.today
		
			case range_type
			when 'weekly'
				start_date = today.beginning_of_month
				end_date = today.end_of_month
				categories = ['WEEK-1', 'WEEK-2', 'WEEK-3', 'WEEK-4']
				leads_grouped = group_leads_by_week(start_date, end_date)
		
			when 'monthly'
				start_date = today.beginning_of_month
				end_date = today.end_of_month
				days_in_month = (start_date..end_date).to_a
				categories = days_in_month.map { |d| "Day #{d.day}" }
				leads_grouped = group_leads_by_day(days_in_month)
		
			when 'yearly'
				start_date = today.beginning_of_year
				end_date = today.end_of_year
				categories = Date::ABBR_MONTHNAMES.compact # ["Jan", "Feb", ..., "Dec"]
				leads_grouped = group_leads_by_month(start_date, end_date)
		
			else
				return render json: { error: "Invalid range. Use weekly, monthly, yearly." }, status: :unprocessable_entity
			end
		
			successful = []
			failed = []
			total = []
		
			categories.each_with_index do |label, i|
				leads = leads_grouped[i] || []
				success_count = leads.count { |l| l.error_message.blank? }
				fail_count = leads.count { |l| l.error_message.present? }
		
				successful << success_count
				failed << fail_count
				total << leads.count
			end
		
			render json: {
				categories: categories,
				series: [
					{ name: "Successful", data: successful },
					{ name: "Failed", data: failed },
					{ name: "Total", data: total }
				],
				status_code: 200
			}
		end

    def score_breakdown_graph
			today = Date.today

			# Determine the range and label based on the param
			range, label = case params[:range]
			when 'week'
					[today.beginning_of_week(:sunday)..today.end_of_week(:saturday), "WEEK OF #{today.strftime('%B %d, %Y').upcase}"]
			when 'month'
					[today.beginning_of_month..today.end_of_month, today.strftime('%B - %Y').upcase]
			when 'year'
					[today.beginning_of_year..today.end_of_year, today.strftime('%Y')]
			else
					return render json: { error: 'Invalid or missing range. Use week, month, or year.' }, status: :unprocessable_entity
			end

			# Fetch leads in the given date range
			leads = Lead.where(created_at: range)

			# Score breakdown using scopes
			high   = leads.with_score_above(60).count
			medium = leads.with_score_between(41, 60).count
			low    = leads.with_score_below(40).count
			total  = leads.count

			render json: {
					data: {
					label: label,
					total_leads: total,
					high: high,
					medium: medium,
					low: low
					},
					status_code: 200
			}
    end

		def user_activity_graph
			range = params[:range] || "weekly"
		
			case range
			when "weekly"
				data = weekly_user_activity
			when "monthly"
				data = monthly_user_activity
			when "yearly"
				data = yearly_user_activity
			else
				render json: { error: "Invalid range" }, status: :unprocessable_entity and return
			end
		
			render json: data
		end
		
		private
		
		def weekly_user_activity
			now = Time.zone.now.beginning_of_week
			buckets = (0..3).map { |i| now + i.weeks }
		
			result = buckets.each_with_index.map do |start_time, idx|
				end_time = start_time + 1.week
				count = User.where(last_activity_at: start_time...end_time).count
				{
				label: "WEEK-#{idx + 1}",
				count: count
				}
			end
		
			result
		end
		
		def monthly_user_activity
			now = Time.zone.now.beginning_of_month
			buckets = (0..11).map { |i| now - i.months }
		
			result = buckets.reverse.each_with_index.map do |start_time, idx|
				end_time = start_time + 1.month
				count = User.where(last_activity_at: start_time...end_time).count
				{
				label: start_time.strftime("%b %Y"),
				count: count
				}
			end
		
			result
		end
		
		def yearly_user_activity
			now = Time.zone.now.beginning_of_year
			buckets = (0..4).map { |i| now - i.years }
		
			result = buckets.reverse.each_with_index.map do |start_time, idx|
				end_time = start_time + 1.year
				count = User.where(last_activity_at: start_time...end_time).count
				{
				label: start_time.year.to_s,
				count: count
				}
			end
		
			result
		end
			
		def group_leads_by_week(start_date, end_date)
			weeks = Array.new(4) { [] }
			Lead.where(created_at: start_date..end_date).find_each do |lead|
				week_index = ((lead.created_at.day - 1) / 7).clamp(0, 3)
				weeks[week_index] << lead
			end
			weeks
		end
			
		def group_leads_by_day(days)
			days.map do |day|
				Lead.where(created_at: day.beginning_of_day..day.end_of_day).to_a
			end
		end
			
		def group_leads_by_month(start_date, end_date)
			months = Array.new(12) { [] }
			Lead.where(created_at: start_date..end_date).find_each do |lead|
				month_index = lead.created_at.month - 1
				months[month_index] << lead
			end
			months
		end
				
	end
  