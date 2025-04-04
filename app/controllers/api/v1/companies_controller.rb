class Api::V1::CompaniesController < ApplicationController
  before_action :authorize_request
  before_action :set_user, only: [:create, :update]

  def create
    company = Company.new(company_params)
    if company.save
      company.user.update(is_onboarded: true)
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

  def show
    begin
      company = Company.includes(
        :industry,
        :key_problem,
        :personalization_tone,
        :custom_tone,
        :personalization_intro,
        :priority_rankings
      ).find(params[:id])
  
      render json: {
        company: CompanySerializer.new(company),
        industry: IndustrySerializer.new(company.industry),
        key_problem: KeyProblemSerializer.new(company.key_problem),
        personalization_tone: PersonalizationToneSerializer.new(company.personalization_tone),
        custom_tone: CustomToneSerializer.new(company.custom_tone),
        personalization_intro: PersonalizationIntroSerializer.new(company.personalization_intro),
        priority_rankings: ActiveModelSerializers::SerializableResource.new(
          company.priority_rankings,
          each_serializer: PriorityRankingSerializer
        ),
        status_code: 200
      }, status: :ok
    rescue ActiveRecord::RecordNotFound
      render json: { error: 'Company not found', status_code: 404 }, status: :not_found
    end
  end
  
  def fetch_all_data
    industries = Industry.select(:id, :name)
    key_problem = KeyProblem.select(:id, :name)
    personalization_tones = PersonalizationTone.select(:id, :name)
    custom_tones = CustomTone.select(:id, :name)
    render json: {
      industries: industries,
      key_problem: key_problem,
      personalization_tones: personalization_tones,
      custom_tones: custom_tones,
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

  def set_user
    user_id = @current_user.id
    params[:company].merge!(user_id: user_id)
  end

  def industry_params
    params.require(:industry).permit(:name)
  end

  def key_problem_params
    params.require(:key_problem).permit(:name)
  end
  
  def company_params
    params.require(:company).permit(:name, :website, :location, :industry_id, :key_problem_id, :personalization_tone_id, :custom_tone_id,  :personalization_intro_id, :user_id)
  end
end
