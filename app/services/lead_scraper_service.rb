require 'httparty'

class LeadScraperService
  API_TOKEN = ENV['APIFY_API_TOKEN']
  BASE_URL = "https://api.apify.com/v2"
  PROFILE_ACTOR_ID = "dev_fusion~linkedin-profile-scraper"
  POSTS_ACTOR_ID = "apimaestro~linkedin-profile-posts"

  def normalize_url(url)
    return nil if url.nil?
    url.strip!
    url = url.gsub(/^http:/, "https:") # force HTTPS
    url = url.split('?').first        # remove tracking params
    url
  end

  def initialize(linkedin_url)
    @linkedin_url = normalize_url(linkedin_url)
  end


  # Orchestration method
  def scrape
    begin
      profile_run_id = trigger_actor_run(PROFILE_ACTOR_ID)
      profile_data = check_run_and_get_dataset(profile_run_id)
      posts_run_id = trigger_actor_run(POSTS_ACTOR_ID)
      posts_data = check_run_and_get_dataset(posts_run_id)
      merged = merge_data(profile_data, posts_data)
      merged
    rescue => e
      if e.message.include?("empty dataset") || e.message.include?("Apify returned empty dataset")
        raise "LinkedIn profile not accessible (private / suspended / invalid URL)."
      elsif e.message.include?("Actor run failed")
        raise "Apify actor failed (rate limited or internal error)."
      else
        raise "Unexpected LinkedIn scraping error: #{e.message}"
      end
    end
  end

  def merge_data(profile, posts)
    return {} if profile.nil? || profile.empty?

    posts_hash = {}
    posts&.first(5)&.each_with_index do |post, idx|
      posts_hash["Post #{idx + 1}".to_sym] = post["text"] || ""
    end

    profile[0].merge(posts_hash)
  end

  # Step 1: Trigger the actor run using POST
  def trigger_actor_run(actor_id)

    run_input = ( actor_id == 'dev_fusion~linkedin-profile-scraper' ) ? { "profileUrls" => [ @linkedin_url ] } : { "username" => @linkedin_url,  "total_posts": 6 }

    response = HTTParty.post(
      "#{BASE_URL}/acts/#{actor_id}/runs?token=#{API_TOKEN}",
      headers: { 'Content-Type' => 'application/json' },
      body: run_input.to_json
    )

    if response.code == 201
      run_id = JSON.parse(response.body).dig('data', 'id')
      puts "Actor run triggered successfully with Run ID: #{run_id}"
      run_id
    else
      raise "Error triggering actor run: #{response.body}"
    end
  end

  # Step 2: Poll the run status until it's completed
  def check_run_and_get_dataset(run_id)
    attempts = 0
    max_attempts = 3
    while attempts < max_attempts
      attempts += 1
      response = HTTParty.get(
        "#{BASE_URL}/actor-runs/#{run_id}?token=#{API_TOKEN}",
        headers: { 'Content-Type' => 'application/json' }
      )

      if response.code == 200
        run_info = JSON.parse(response.body)
        status = run_info.dig('data', 'status')
        puts "Run status: #{status}"

        if status == 'SUCCEEDED'
          dataset_id = run_info.dig('data', 'defaultDatasetId')
          return fetch_dataset(dataset_id)
        elsif status == 'FAILED'
          raise "Actor run failed."
        else
          sleep 10 # wait before checking again
        end
      else
        raise "Error checking run status: #{response.body}"
      end
    end
  
    raise "Maximum attempts (#{max_attempts}) reached. Run did not succeed."

  rescue HTTParty::Error => e
    raise "HTTP error while scraping LinkedIn: #{e.message}"
  rescue StandardError => e
    raise "Unexpected error while scraping LinkedIn: #{e.message}"
  end

  def fetch_dataset(dataset_id)
    response = HTTParty.get(
      "#{BASE_URL}/datasets/#{dataset_id}/items?token=#{API_TOKEN}",
      headers: { 'Content-Type' => 'application/json' }
    )

    if response.code == 200
      dataset = JSON.parse(response.body)
      if dataset.empty?
        raise "Apify returned empty dataset (profile might be private or invalid)."
      end
      dataset
    else
      raise "Error fetching dataset: #{response.body}"
    end
  end

end
