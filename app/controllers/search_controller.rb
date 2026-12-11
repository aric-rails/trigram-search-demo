class SearchController < ApplicationController
  def index
    query = params[:q].to_s.strip

    render json: {
      query: query,
      mode: query.length < 3 ? "like" : "trigram",
      results: Post.search(query).limit(20).map do |post|
        { id: post.id, title: post.title, body: post.body }
      end
    }
  end
end
