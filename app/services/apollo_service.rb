# app/services/apollo_service.rb
class ApolloService
  include HTTParty
  base_uri 'https://api.apollo.io/v1'

  def initialize
		@headers = { "X-Api-Key" => "_NsUTAurzIOo1eNctG8OWA", "Content-Type" => "application/json" }
  end

def search_leads(q_keywords = nil, q_person_name = nil, person_titles = [], person_not_titles = [], organization_ids = [], person_locations = [], person_not_locations = [])
  query_params = {
    page: 1,
    per_page: 5
  }

  query_params[:q_keywords] = q_keywords if q_keywords && !q_keywords.strip.empty?
  query_params[:q_person_name] = q_person_name if q_person_name && !q_person_name.strip.empty?
  query_params[:person_titles] = person_titles if person_titles.any?
  query_params[:person_not_titles] = person_not_titles if person_not_titles.any?
  query_params[:organization_ids] = organization_ids if organization_ids.any?
  query_params[:person_locations] = person_locations if person_locations.any?
  query_params[:person_not_locations] = person_not_locations if person_not_locations.any?

  self.class.get(
    '/mixed_people/search',
    headers: @headers,
    query: query_params
  )
end

	
end