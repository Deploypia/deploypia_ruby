module Deploypia
  DEFAULT_BASE_URL = "https://www.deploypia.com/api/v1".freeze

  # Builds a picture link without a network call.
  def self.url(id, w: nil, h: nil, fit: nil, format: nil, base_url: DEFAULT_BASE_URL)
    query = { "w" => w, "h" => h, "fit" => fit, "format" => format }.reject { |_, v| v.nil? }
    out = "#{base_url.chomp('/')}/storage/d/#{URI.encode_www_form_component(id)}"
    query.empty? ? out : "#{out}?#{URI.encode_www_form(query)}"
  end
end
