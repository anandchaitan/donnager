class Api::V1::SavedSearchesController < ApplicationController
	  before_action :authorize_request
  
    def index
      render json: { saved_searches: @current_user.saved_searches, status_code: 200 }, status: :ok
    end
  
    def create
      begin
      search = @current_user.saved_searches.create!(
        name: params[:name],
        filters: params[:filters]
      )
      render json: { search: search, status_code: 200 }, status: :created
      rescue => e
        render json: { error: e.message, status_code: 400 }, status: :unprocessable_entity
      end
    end
  
    def show
      search = @current_user.saved_searches.find(params[:id])
      results = SearchService.new(search.filters).run
      search.update(results_count: results.size, last_run_at: Time.current)
      render json: { search: search, results: results, status_code: 200 }, status: :ok
    end
  
    def destroy
      @current_user.saved_searches.find(params[:id]).destroy
      render json: { message: "Saved search deleted successfully", status_code: 200 }, status: :ok
    end
  end
  