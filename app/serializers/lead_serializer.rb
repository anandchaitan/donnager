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
             :experiences,
             :error_message,
             :post_1,
             :post_2,
             :post_3,
             :post_4,
             :post_5
             :personalization_messages

             #has_many :personalization_messages, serializer: PersonalizationMessageSerializer
  def personalization_messages
    ActiveModelSerializers::SerializableResource.new(object.personalization_messages,each_serializer: PersonalizationMessageSerializer,params: @instance_options[:params])
  end             
end
