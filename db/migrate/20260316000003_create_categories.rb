# frozen_string_literal: true

class CreateCategories < ActiveRecord::Migration[8.2]
  def change
    create_table :categories do |t|
      t.string :name, null: false
      t.string :category_type, null: false
      t.string :color, null: false, default: "#6366f1"
      t.timestamps
    end

    add_index :categories, :category_type
    add_index :categories, :name, unique: true
  end
end
