# app/models/loan.rb

# app/models/loan.rb

class Loan < ApplicationRecord
  STATES = %w[
    AC AL AP AM BA CE DF ES GO
    MA MT MS MG PA PB PR PE PI
    RJ RN RS RO RR SC SP SE TO
  ].freeze

  validates :amount,
            presence: true,
            numericality: { greater_than: 0 }

  validates :state,
            presence: true,
            length: { is: 2 },
            inclusion: { in: STATES }

  before_validation :normalize_state

  private

  def normalize_state
    self.state = state&.upcase
  end
end
