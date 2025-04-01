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

  private

  def company_params
    params.require(:company).permit(:name, :website, :location, :industry, :key_problem, :personalizations_count, :personalization_tone, :custom_tone, :user_id)
  end
end
