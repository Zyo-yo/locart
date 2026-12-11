module Customers
  class SessionsController < Devise::SessionsController
    def create
      super do |customer|
        customer.update_column(:last_login_at, Time.current)
      end
    end
  end
end
