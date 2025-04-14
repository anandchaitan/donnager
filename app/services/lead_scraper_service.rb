require 'httparty'

class LeadScraperService
  include HTTParty
  base_uri 'https://api.apify.com/v2'

  def initialize(linkedin_url)
    @linkedin_url = linkedin_url
    @token = ENV['APIFY_API_TOKEN']
    @actor_id = '2SyF0bVxmgGr8IVCZ'
  end

  def scrape
    response = self.class.post(
      "/acts/#{@actor_id}/runs?token=#{@token}",
      body: { profileUrls: [@linkedin_url] }.to_json,
      headers: { 'Content-Type' => 'application/json' }
    )
  
    unless response.success?
      raise "Failed to start Apify actor. Response: #{response.body}"
    end
  
    run_id = response.parsed_response.dig('data', 'id')
    raise "Run ID not found in response" if run_id.blank?
  
    sleep 10
  
    dataset_response = self.class.get(
      "/actor-runs/#{run_id}/dataset/items?token=#{@token}"
    )
  
    unless dataset_response.success?
      raise "Failed to fetch dataset items. Response: #{dataset_response.body}"
    end
  
    items = dataset_response.parsed_response
    raise "No data found in Apify dataset" if items.blank?
  
    items.first.symbolize_keys
  rescue HTTParty::Error => e
    raise "HTTP error while scraping LinkedIn: #{e.message}"
  rescue StandardError => e
    raise "Unexpected error while scraping LinkedIn: #{e.message}"
  end
end
