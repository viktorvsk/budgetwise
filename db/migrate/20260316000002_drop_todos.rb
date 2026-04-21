# frozen_string_literal: true

class DropTodos < ActiveRecord::Migration[8.2]
  def change
    drop_table :todos
  end
end
