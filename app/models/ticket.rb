class Ticket < ApplicationRecord
  belongs_to :user
  has_many :ticket_messages, dependent: :destroy

  enum status: {
    open: 0,
    in_progress: 1,
    closed: 2
  }
end
