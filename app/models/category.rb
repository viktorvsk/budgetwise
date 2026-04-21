# frozen_string_literal: true

class Category < ApplicationRecord
  TYPES = %w[income expense].freeze
  DEFAULT_COLOR = "#6366f1"

  has_many :transactions, dependent: :restrict_with_error
  has_many :projections, dependent: :restrict_with_error

  validates :name, presence: true, length: { maximum: 100 }, uniqueness: true
  validates :category_type, presence: true, inclusion: { in: TYPES }
  validates :color, presence: true, format: { with: /\A#[0-9A-Fa-f]{6}\z/ }

  scope :income, -> { where(category_type: "income") }
  scope :expense, -> { where(category_type: "expense") }
  scope :ordered, -> { order(:category_type, :name) }

  def income?
    category_type == "income"
  end

  def expense?
    category_type == "expense"
  end
end
