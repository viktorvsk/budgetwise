# frozen_string_literal: true

class CreateAccountSettings < ActiveRecord::Migration[8.2]
  def change
    create_table :account_settings do |t|
      t.decimal :starting_balance, precision: 15, scale: 2, null: false, default: 0
      t.timestamps
    end
  end
end
