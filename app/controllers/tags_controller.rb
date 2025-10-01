class TagsController < ApplicationController
  def autocomplete
    query = params[:q].to_s.strip
    
    if query.length < 2
      render json: []
      return
    end

    tags = Tag.search(query).by_name.limit(10)
    suggestions = tags.map { |tag| { id: tag.id, name: tag.name } }
    
    render json: suggestions
  end
end
