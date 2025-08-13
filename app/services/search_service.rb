class SearchService

	def initialize(filters)
		@filters = filters
	end

	def run
		puts "Running search with filters: #{@filters}"
		ApolloService.new.search_leads(
			@filters[:q_keywords],
			@filters[:q_person_name],
			@filters[:person_titles],
			@filters[:person_not_titles],
			@filters[:organization_ids],
			@filters[:person_locations],
			@filters[:person_not_locations]
		)
	end

end
