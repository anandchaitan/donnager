class Api::V1::CompaniesController < ApplicationController

  def create
    company = Company.new(company_params)
    if company.save
      render json: { message: 'Company created successfully', company: CompanySerializer.new(company), status_code: 200 }, status: :created
    else
      render json: { errors: company.errors.full_messages, status_code: 400 }, status: :bad_request
    end
  end

  def update
    company = Company.find(params[:id])
    if company.update(company_params)
      render json: { message: 'Company updated successfully', company: CompanySerializer.new(company), status_code: 200 }, status: :ok
    else
      render json: { errors: company.errors.full_messages, status_code: 400 }, status: :bad_request
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Company not found', status_code: 404 }, status: :not_found
  end

  def edit
    industries = Industry.select(:id, :name)
    personalization_tones = PersonalizationTone.select(:id, :name)
    formatted_industries = ActiveModel::SerializableResource.new(industries, each_serializer: IndustrySerializer).as_json
    formatted_tones = ActiveModel::SerializableResource.new(personalization_tones, each_serializer: PersonalizationToneSerializer).as_json
    company = Company.find(params[:id])
    render json: { company: CompanySerializer.new(company), status_code: 200 }, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Company not found', status_code: 404 }, status: :not_found
  end


  def show
    company = Company.find(params[:id])
    render json: { company: CompanySerializer.new(company), status_code: 200 }, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Company not found', status_code: 404 }, status: :not_found
  end

  def fetch_all_data
    industries = Industry.select(:id, :name)
    personalization_tones = PersonalizationTone.select(:id, :name)
    # industries = Industry.includes(:key_problems).select(:id, :name)
    # personalization_tones = PersonalizationTone.includes(:custom_tones).select(:id, :name)
    
    formatted_industries = ActiveModel::SerializableResource.new(industries, each_serializer: IndustrySerializer).as_json
    formatted_tones = ActiveModel::SerializableResource.new(personalization_tones, each_serializer: PersonalizationToneSerializer).as_json
      
    render json: {
      industries: formatted_industries,
      personalization_tones: formatted_tones,
      status_code: 200
    }, status: :ok
  rescue StandardError => e
    render json: { error: e.message, status_code: 500 }, status: :internal_server_error
  end

  def create_industry
    industry = Industry.new(industry_params)
    if industry.save
      render json: { message: 'Industry created successfully', industry: industry.name, status_code: 200 }, status: :created
    else
      render json: { errors: industry.errors.full_messages, status_code: 400 }, status: :bad_request
    end
  end

  def create_key_problem
    key_problem = KeyProblem.new(key_problem_params)
    if key_problem.save
      render json: { message: 'Key Problem created successfully', key_problem: key_problem.name, status_code: 200 }, status: :created
    else
      render json: { errors: key_problem.errors.full_messages, status_code: 400 }, status: :bad_request
    end
  end

  private

  def industry_params
    params.require(:industry).permit(:name)
  end

  def key_problem_params
    params.require(:key_problem).permit(:name)
  end
  
  def company_params
    # Permit required company parameters
    params.require(:company).permit(:name, :website, :location, :industry_id, :key_problem_id, :personalizations_count, :personalization_tone_id, :custom_tone_id, :user_id)
  end
end
