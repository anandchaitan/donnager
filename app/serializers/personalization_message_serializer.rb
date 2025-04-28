class PersonalizationMessageSerializer < ActiveModel::Serializer

    attributes :id, :content, :like_status

    def like_status
      return false unless @instance_options[:params].present?

      current_user_id = @instance_options[:params][:current_user]
      record = UserPersonalizedMessage.find_by(
        user_id: current_user_id,
        personalization_message_id: object.id
      )
      record&.like_status
    end

end
