class LlmVarietiesController < ApplicationController
  def new
  end

  def create
    query = params[:query].to_s.strip

    if query.blank?
      redirect_to new_llm_variety_path, alert: "Please enter a plant and variety name."
      return
    end

    result = VarietyCreator.new.create(query)

    if result[:error]
      redirect_to new_llm_variety_path, alert: result[:error]
    else
      redirect_to plant_variety_path(result[:plant], result[:variety]),
        notice: "#{result[:variety].display_name} created with AI-populated data."
    end
  rescue RubyLLM::RateLimitError
    redirect_to new_llm_variety_path, alert: "AI rate limit exceeded. Please wait a minute and try again."
  end
end
