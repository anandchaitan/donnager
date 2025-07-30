class Api::V1::Admin::PerformanceController < ApplicationController
    before_action :authorize_request
    before_action :authorize_admin!
  
		def personalization_performance_graph
			range_type = params[:range] || 'week'
			today = Date.today
		
			case range_type
			when 'week'
				start_date = today.beginning_of_week(:sunday)
				end_date = today.end_of_week(:saturday)
				categories = (0..6).map { |i| (start_date + i.days).strftime('%A') } # ["Sunday", ..., "Saturday"]
				leads_grouped = group_leads_by_day(start_date, end_date)
		
			when 'month'
				start_date = today.beginning_of_month
				end_date = today.end_of_month
				categories = build_week_labels_for_month(start_date, end_date)        # ["WEEK-1", "WEEK-2", ...]
				leads_grouped = group_leads_by_week(start_date, end_date)
		
			when 'year'
				start_date = today.beginning_of_year
				end_date = today.end_of_year
				categories = Date::ABBR_MONTHNAMES.compact                            # ["Jan", ..., "Dec"]
				leads_grouped = group_leads_by_month(start_date, end_date)
		
			else
				return render json: { error: "Invalid range. Use week, month, or year." }, status: :unprocessable_entity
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
			range = params[:range] || "week"
		
			case range
			when "week"
				data = weekly_user_activity
			when "month"
				data = monthly_user_activity
			when "year"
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
			
		def group_leads_by_day(start_date, end_date)
			range = start_date.beginning_of_day..end_date.end_of_day
			leads = Lead.where(created_at: range).to_a
		
			(start_date..end_date).map do |day|
				day_range = day.beginning_of_day..day.end_of_day
				leads.select { |l| l.created_at >= day_range.begin && l.created_at <= day_range.end }
			end
		end
		
			
		def group_leads_by_week(start_date, end_date)
			leads = Lead.where(created_at: start_date.beginning_of_day..end_date.end_of_day).to_a
			weeks = []
		
			current = start_date.beginning_of_week(:sunday)
			while current <= end_date
				week_range = current.beginning_of_day..(current + 6.days).end_of_day
				weeks << leads.select { |l| l.created_at >= week_range.begin && l.created_at <= week_range.end }
				current += 1.week
			end
		
			weeks
		end
		
			
		def group_leads_by_month(start_date, end_date)
			leads = Lead.where(created_at: start_date.beginning_of_day..end_date.end_of_day).to_a
			(1..12).map do |month|
				month_start = Date.new(start_date.year, month, 1)
				month_end = month_start.end_of_month
				range = month_start.beginning_of_day..month_end.end_of_day
		
				leads.select { |l| l.created_at >= range.begin && l.created_at <= range.end }
			end
		end
		
		
				
	end
  