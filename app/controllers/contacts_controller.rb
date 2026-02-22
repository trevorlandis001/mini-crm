class ContactsController < ApplicationController
  before_action :set_contact,       only: %i[show edit update destroy]
  before_action :authorize_contact, only: %i[show edit update destroy]
  skip_after_action :verify_authorized, only: :index

  def index
    @contacts = policy_scope(Contact).ordered.includes(:primary_user)
  end

  def new
    @contact = Contact.new
    authorize @contact
  end

  def create
    @contact = Contact.new(contact_params)
    @contact.primary_user = current_user
    authorize @contact

    if @contact.save
      redirect_to @contact, notice: "Contact created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @sales   = @contact.sales.ordered.includes(:user)
    @budgets = @contact.budgets.ordered.includes(:user)
  end

  def edit; end

  def update
    if @contact.update(contact_params)
      redirect_to @contact, notice: "Contact updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @contact.destroy
    redirect_to contacts_path, notice: "Contact deleted."
  end

  private

  def set_contact
    @contact = Contact.find(params[:id])
  end

  def authorize_contact
    authorize @contact
  end

  def contact_params
    params.require(:contact).permit(:name, :email, :phone, :company, :notes)
  end
end
