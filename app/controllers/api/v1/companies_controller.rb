class Api::V1::CompaniesController < ApplicationController
  before_action :authorize_request
  before_action :set_user, only: [:create, :update]
  before_action :set_company, only: [:update, :show]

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
    if @company.update(company_params)
      handle_personalization_limits(@company)

      render json: {
        message: 'Company updated successfully',
        company: CompanySerializer.new(@company),
        status_code: 200
      }, status: :ok
    else
      render json: {
        error: @company.errors.full_messages,
        status_code: 400
      }, status: :bad_request
    end
  end

  def show
    
    # Get company with all associations
    @company = Company.find(params[:id])
  
    render json: {
      company: CompanySerializer.new(@company),
      status_code: 200
    }, status: :ok
  end
  
  def fetch_all_data
    industries = Industry.select(:id, :name)
    personalization_tones = PersonalizationTone.includes(:custom_tones).all
    personalization_intro = PersonalizationIntro.select(:id, :name, :count)
  
    render json: {
      industries: ActiveModelSerializers::SerializableResource.new(industries, each_serializer: IndustrySerializer),
      personalization_tones: ActiveModelSerializers::SerializableResource.new(personalization_tones, each_serializer: PersonalizationToneSerializer),
      status_code: 200
    }, status: :ok
  rescue StandardError => e
    render json: { error: e.message, status_code: 500 }, status: :internal_server_error
  end
  

  private

  def set_company
    @company = Company.includes(
      :industry,
      :personalization_tone,
      :custom_tones,
      :priority_rankings
    ).find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Company not found', status_code: 404 }, status: :not_found
  end  

  def handle_personalization_limits(company)
    intro = company.personalization_intro
    return unless intro.present?
  
    expected_count = intro.count
    limits_params = company_params[:personalization_limits_attributes] || []
  
    existing_limits = company.personalization_limits.where(personalization_intro_id: intro.id)
  
    limits_params.each do |limit_param|
      next unless limit_param[:name].present?
  
      if limit_param[:id].present?
        limit = existing_limits.find_by(id: limit_param[:id])
        if limit
          limit.update(
            character_limit: limit_param[:character_limit]
          )
        end
      else
        company.personalization_limits.create!(
          name: limit_param[:name],
          character_limit: limit_param[:character_limit],
          personalization_intro_id: intro.id,
          company_id: company.id
        )
      end
    end
  
    existing_limits = company.personalization_limits.where(personalization_intro_id: intro.id)
  
    if existing_limits.count > expected_count
      extra_limits = existing_limits.order(created_at: :desc).limit(existing_limits.count - expected_count)
      extra_limits.each(&:destroy)
    end
  
    if existing_limits.count < expected_count
      missing_count = expected_count - existing_limits.count
  
      missing_count.times do |i|
        company.personalization_limits.create!(
          name: "Personalization #{existing_limits.count + i + 1}",
          character_limit: 200,
          personalization_intro_id: intro.id,
          company_id: company.id
        )
      end
    end
  end
  

  def set_user
    user_id = @current_user.id
    params[:company].merge!(user_id: user_id)
  end

  def company_params
    params.require(:company).permit(
      :name,
      :website,
      :location,
      :industry_id,
      :key_problem,
      :personalization_count,
      :personalization_tone_id,
      :user_id,
      custom_tone_ids: []
      )
  end
end
