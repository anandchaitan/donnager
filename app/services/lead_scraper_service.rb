# app/services/lead_scraper_service.rb
class LeadScraperService
    def initialize(linkedin_url)
      @linkedin_url = linkedin_url
      @client = Apify::Client.new(token: ENV['APIFY_API_TOKEN'])
    end
  
    def scrape
      actor_id = 'apify/actor-to-scrape-linkedin' # Replace with actual actor if different
      run_input = { "profileUrl" => @linkedin_url }
  
      run = @client.actor(actor_id).call(run_input: run_input)
  
      # Poll for results
      dataset_items = @client.dataset(run["defaultDatasetId"]).items
  
      dataset_items.first.symbolize_keys
    end
  end
  