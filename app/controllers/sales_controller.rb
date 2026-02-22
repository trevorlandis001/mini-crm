class SalesController < ApplicationController
  before_action :set_contact,    only: %i[index new create]
  before_action :set_sale,       only: %i[show edit update destroy]
  before_action :authorize_sale, only: %i[show edit update destroy]
  skip_after_action :verify_authorized, only: :index

  def index
    @sales = policy_scope(
      @contact ? @contact.sales : Sale.all
    ).ordered.includes(:contact, :user)
  end

  def new
    @sale = Sale.new(contact: @contact, sold_on: Date.today)
    authorize @sale
  end

  def create
    @sale = Sale.new(sale_params)
    @sale.user    = current_user
    @sale.contact = @contact if @contact
    authorize @sale

    if @sale.save
      redirect_to @sale.contact, notice: "Sale recorded."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show; end

  def edit; end

  def update
    if @sale.update(sale_params)
      redirect_to @sale.contact, notice: "Sale updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    contact = @sale.contact
    @sale.destroy
    redirect_to contact, notice: "Sale deleted."
  end

  private

  def set_contact
    @contact = Contact.find(params[:contact_id]) if params[:contact_id]
  end

  def set_sale
    @sale = Sale.find(params[:id])
  end

  def authorize_sale
    authorize @sale
  end

  def sale_params
    params.require(:sale).permit(:contact_id, :amount, :sold_on, :description)
  end
end
