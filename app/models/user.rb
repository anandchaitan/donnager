class User < ApplicationRecord
    has_secure_password # Enables bcrypt for password hashing
    enum wizard_step: { not_started: 0, step1: 1, step2: 2, step3: 3, step4: 4, completed: 5 }
    validates :email, presence: true, uniqueness: true
  end
  