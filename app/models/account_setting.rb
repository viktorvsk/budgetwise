# frozen_string_literal: true

class AccountSetting < ApplicationRecord
  validates :starting_balance, presence: true, numericality: true

  def self.current
    first_or_create!(starting_balance: 0)
  end
end
