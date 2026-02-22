class BudgetsController < ApplicationController
  before_action :set_contact, only: %i[new create]
  before_action :set_budget,  only: %i[edit update destroy]
  before_action :authorize_budget, only: %i[edit update destroy]

  def new
    @budget = Budget.new(contact: @contact, user: current_user, year: Date.today.year)
    authorize @budget
  end

  def create
    @budget = Budget.new(budget_params)
    @budget.user    = current_user
    @budget.contact = @contact if @contact
    authorize @budget

    if @budget.save
      redirect_to @budget.contact, notice: "Budget saved."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @budget.update(budget_params)
      redirect_to @budget.contact, notice: "Budget updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    contact = @budget.contact
    @budget.destroy
    redirect_to contact, notice: "Budget deleted."
  end

  private

  def set_contact
    @contact = Contact.find(params[:contact_id]) if params[:contact_id]
  end

  def set_budget
    @budget = Budget.find(params[:id])
  end

  def authorize_budget
    authorize @budget
  end

  def budget_params
    params.require(:budget).permit(:contact_id, :year, :amount)
  end
end
