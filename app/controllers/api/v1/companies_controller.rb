class Api::V1::CompaniesController < ApplicationController
  def create
    company = Company.new(company_params)
    if company.save
      render json: { message: 'Company created successfully', company: CompanySerializer.new(company), status_code: 200 }, status: :created
    else
      render json: { errors: company.errors.full_messages, status_code: 400 }, status: :unprocessable_entity
    end
  end

  def update
    company = Company.find(params[:id])
    if company.update(company_params)
      render json: { message: 'Company updated successfully', company: CompanySerializer.new(company), status_code: 200 }, status: :ok
    else
      render json: { errors: company.errors.full_messages, status_code: 400 }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Company not found', status_code: 404 }, status: :not_found
  end

  def fetch_metadata
    industries = Industry.all.pluck(:name)
    key_problems = KeyProblem.all.pluck(:name)
    
    render json: {
      industries: industries,
      key_problems: key_problems,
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
      render json: { errors: industry.errors.full_messages, status_code: 400 }, status: :unprocessable_entity
    end
  end

  def create_key_problem
    key_problem = KeyProblem.new(key_problem_params)
    if key_problem.save
      render json: { message: 'Key Problem created successfully', key_problem: key_problem.name, status_code: 200 }, status: :created
    else
      render json: { errors: key_problem.errors.full_messages, status_code: 400 }, status: :unprocessable_entity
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
    params.require(:company).permit(:name, :website, :location, :industry, :key_problem, :personalizations_count, :personalization_tone, :custom_tone, :user_id)
  end
end
