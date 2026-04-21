# frozen_string_literal: true

class TransactionsController < ApplicationController
  before_action :set_transaction, only: [:edit, :update, :destroy]

  def index
    @month = parse_month_param
    @transactions = Transaction.includes(:category).in_month(@month).by_date
    @categories = Category.ordered
    @transaction = Transaction.new(occurred_on: Date.today)
  end

  def create
    @transaction = Transaction.new(transaction_params)
    if @transaction.save
      redirect_to transactions_path(month: @transaction.occurred_on.strftime("%Y-%m")), notice: "Transaction added."
    else
      @month = @transaction.occurred_on&.beginning_of_month || Date.today.beginning_of_month
      @transactions = Transaction.includes(:category).in_month(@month).by_date
      @categories = Category.ordered
      render :index, status: :unprocessable_entity
    end
  end

  def edit
    @categories = Category.ordered
  end

  def update
    if @transaction.update(transaction_params)
      redirect_to transactions_path(month: @transaction.occurred_on.strftime("%Y-%m")), notice: "Transaction updated."
    else
      @categories = Category.ordered
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    month = @transaction.occurred_on.strftime("%Y-%m")
    @transaction.destroy
    redirect_to transactions_path(month: month), notice: "Transaction deleted."
  end

  private

  def set_transaction
    @transaction = Transaction.find(params[:id])
  end

  def parse_month_param
    params[:month] ? Date.strptime(params[:month], "%Y-%m").beginning_of_month : Date.today.beginning_of_month
  rescue Date::Error
    Date.today.beginning_of_month
  end

  def transaction_params
    params.require(:transaction).permit(:amount, :description, :occurred_on, :category_id)
  end
end
