require "socket"
require "deploypia"

ID = "11111111-2222-3333-4444-555555555555".freeze
ROW = %({"id":"#{ID}","folder":"blog","key":"k","name":"a.png","content_type":"image/png","size":3,"width":1,"height":1,"created_at":"2026-12-19T00:00:00Z"}).freeze

# A one-shot HTTP server on a free port: records each request and answers with a fixed status and body.
class MockServer
  attr_reader :requests, :base_url

  def initialize(status, body)
    @requests = []
    @server = TCPServer.new("127.0.0.1", 0)
    @base_url = "http://127.0.0.1:#{@server.addr[1]}"
    @thread = Thread.new do
      loop do
        sock = @server.accept
        line = sock.gets
        headers = {}
        while (l = sock.gets) && l != "\r\n"
          k, v = l.split(": ", 2)
          headers[k.downcase] = v.strip
        end
        data = (n = headers["content-length"].to_i) > 0 ? sock.read(n) : ""
        @requests << { line: line.strip, headers: headers, body: data }
        sock.write "HTTP/1.1 #{status} X\r\nContent-Type: application/json\r\nContent-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}"
        sock.close
      end
    end
  end

  def close
    @thread.kill
    @server.close
  end
end

def with_mock(status, body)
  m = MockServer.new(status, body)
  yield Deploypia.create_client(api_key: "spt_key", base_url: m.base_url), m
ensure
  m&.close
end
