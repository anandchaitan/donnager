# app/services/apollo_service.rb
class ApolloService
  include HTTParty
  base_uri 'https://api.apollo.io/v1'

  def initialize
		@headers = { "X-Api-Key" => "_NsUTAurzIOo1eNctG8OWA", "Content-Type" => "application/json" }
  end

def search_leads(params = {})
  query_params = {
    page: params[:page] || 1,
    per_page: params[:per_page] || 20  
  }

  params = params.transform_values { |v| JSON.parse(v) rescue v }

  query_params[:person_titles] = params[:person_titles] if params[:person_titles].present?
  query_params[:person_locations] = params[:person_locations] if params[:person_locations].present?
  query_params[:q_keywords] = params[:q_keywords] if params[:q_keywords].present?
  query_params[:q_person_name] = params[:q_person_name] if params[:q_person_name].present?
  query_params[:person_not_titles] = params[:person_not_titles] if params[:person_not_titles].present?
  query_params[:organization_ids] = params[:organization_ids] if params[:organization_ids].present?
  query_params[:person_not_locations] = params[:person_not_locations] if params[:person_not_locations].present?

  puts "Query params: #{query_params}"

  self.class.get(
    '/mixed_people/search',
    headers: @headers,
    query: query_params
  )
end

	
end