class ShippingAddressesController < ApplicationController
  before_action :authenticate_customer!
  before_action :load_address_form

  def edit
  end

  def update
    @customer.assign_attributes(address_params)
    postal_code = @customer.shipping_postal_code.to_s.upcase.gsub(/\s+/, "")
    @customer.shipping_postal_code = postal_code.sub(/\A(.{3})(.{3})\z/, '\1 \2')

    if @customer.save(context: :shipping_address)
      destination = params[:from] == "checkout" ? checkout_path : edit_shipping_address_path
      redirect_to destination, notice: "Shipping address saved.", status: :see_other
    else
      render :edit, status: 422
    end
  end

  private

  def load_address_form
    @customer = current_customer
    @provinces = Province.order(:name)
  end

  def address_params
    params.require(:customer).permit(:shipping_street, :shipping_city, :shipping_postal_code, :province_id)
  end
end
