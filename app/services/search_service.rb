class SearchService

	def initialize(filters)
		@filters = filters
	end

	def run
		people = Person.all
		people = people.where(location: @filters[:location]) if @filters[:location].present?
		people = people.where(job_title: @filters[:job_title]) if @filters[:job_title].present?
		people
	end

end
