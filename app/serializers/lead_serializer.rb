class LeadSerializer < ActiveModel::Serializer
  attributes :id,
             :first_name,
             :last_name,
             :full_name,
             :email,
             :mobile,
             :linkedin_url,
             :headline,
             :location,
             :about,
             :company_name,
             :designation,
             :title,
             :experiences

             has_many :personalization_messages, serializer: PersonalizationMessageSerializer
end
