module Deploypia
  # Raised for every non-success answer, with the HTTP status and the raw response body.
  class ApiError < StandardError
    attr_reader :status, :body

    def initialize(message, status, body = nil)
      super(message)
      @status = status
      @body = body
    end

    def detail
      JSON.parse(@body.to_s)["detail"]
    rescue JSON::ParserError
      nil
    end
  end
  DeploypiaApiError = ApiError
end
