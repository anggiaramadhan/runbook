class TagsController < ApplicationController
  def index
    @tags = Tag.popular
    render plain: @tags.map(&:name).join(", ")
  end
end
