module Deploypia
  def self.create_client(api_key:, base_url: DEFAULT_BASE_URL)
    Client.new(api_key: api_key, base_url: base_url)
  end

  class Client
    attr_reader :storage, :base_url

    def initialize(api_key:, base_url: DEFAULT_BASE_URL)
      raise ArgumentError, "Deploypia needs an api_key" if api_key.nil? || api_key.empty?
      @api_key = api_key
      @base_url = base_url.chomp("/")
      @storage = Resources::Storage.new(self)
    end

    def url(id, **options)
      Deploypia.url(id, base_url: @base_url, **options)
    end

    # :nodoc:
    def request(method, path, auth:, body: nil, content_type: nil)
      uri = URI("#{@base_url}#{path}")
      req = Net::HTTP.const_get(method.capitalize).new(uri)
      req["Authorization"] = "Bearer #{auth}"
      req["Content-Type"] = content_type if content_type
      req.body = body if body
      res = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") { |http| http.request(req) }
      raw = res.body.to_s
      unless res.is_a?(Net::HTTPSuccess)
        message = begin
          JSON.parse(raw)["error"]
        rescue JSON::ParserError, TypeError
          nil
        end
        raise ApiError.new(message || "Request failed with #{res.code}", res.code.to_i, raw)
      end
      raw.empty? ? nil : JSON.parse(raw)
    end
  end
end
