class PagesController < ApplicationController
  def show
    @page = Page.find_by!(slug: request.path_parameters.fetch(:slug))
  end
end