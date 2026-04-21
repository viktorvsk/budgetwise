# frozen_string_literal: true

class ProjectionsController < ApplicationController
  before_action :set_projection, only: [:edit, :update, :destroy]

  def index
    @projections = Projection.includes(:category).by_date
    @categories = Category.ordered
    @projection = Projection.new(projected_on: Date.today.beginning_of_month >> 1)
  end

  def create
    @projection = Projection.new(projection_params)
    if @projection.save
      redirect_to projections_path, notice: "Projection added."
    else
      @projections = Projection.includes(:category).by_date
      @categories = Category.ordered
      render :index, status: :unprocessable_entity
    end
  end

  def edit
    @categories = Category.ordered
  end

  def update
    if @projection.update(projection_params)
      redirect_to projections_path, notice: "Projection updated."
    else
      @categories = Category.ordered
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @projection.destroy
    redirect_to projections_path, notice: "Projection deleted."
  end

  def settings
    @account_setting = AccountSetting.current
  end

  def update_settings
    @account_setting = AccountSetting.current
    if @account_setting.update(account_setting_params)
      redirect_to projections_path, notice: "Starting balance updated."
    else
      render :settings, status: :unprocessable_entity
    end
  end

  private

  def set_projection
    @projection = Projection.find(params[:id])
  end

  def projection_params
    params.require(:projection).permit(:amount, :description, :projected_on, :category_id, :is_recurring, :recurrence_months)
  end

  def account_setting_params
    params.require(:account_setting).permit(:starting_balance)
  end
end
