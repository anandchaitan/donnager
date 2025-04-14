require 'apify_client'

class LeadScraperService
  API_TOKEN = ENV['APIFY_API_TOKEN']
  ACTOR_ID = 'dev_fusion~linkedin-profile-scraper'

  def initialize(linkedin_url)
    @linkedin_url = linkedin_url
    @client = ApifyClient::Client.new(token: API_TOKEN)
  end

  def scrape
    # Step 1: Start the actor
    run = @client.actor(ACTOR_ID).call(run_input: { profileUrls: [@linkedin_url] })

    puts "Actor run started with ID: #{run[:id]}"

    # Step 2: Wait for run to finish
    @client.wait_for_run_to_finish(run[:id]) do |updated_run|
      puts "Status: #{updated_run[:status]}"
      updated_run[:status] == 'SUCCEEDED' || updated_run[:status] == 'FAILED'
    end

    # Step 3: Fetch dataset
    dataset_items = @client.dataset(run[:default_dataset_id]).list_items.items
    puts "Fetched dataset: #{dataset_items}"
    dataset_items
  end
end
