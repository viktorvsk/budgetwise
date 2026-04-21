# frozen_string_literal: true

class Transaction < ApplicationRecord
  belongs_to :category

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :occurred_on, presence: true

  scope :income, -> { joins(:category).where(categories: { category_type: "income" }) }
  scope :expense, -> { joins(:category).where(categories: { category_type: "expense" }) }
  scope :in_month, ->(date) { where(occurred_on: date.beginning_of_month..date.end_of_month) }
  scope :by_date, -> { order(occurred_on: :desc, created_at: :desc) }
  scope :up_to, ->(date) { where(occurred_on: ..date) }
  scope :after, ->(date) { where(occurred_on: date..) }

  delegate :income?, :expense?, :category_type, to: :category

  def signed_amount
    income? ? amount : -amount
  end
end
