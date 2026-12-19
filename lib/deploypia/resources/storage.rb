module Deploypia
  module Resources
    class Storage
      def initialize(client)
        @client = client
      end

      # data is a String of bytes. Returns a StoredFile with id, url, size and type.
      def upload(data, folder: nil, name: nil, accept_rules: false)
        send_file("/storage/files", @client.instance_variable_get(:@api_key), data, folder, name, accept_rules)
      end

      # Uploads with a token a server made, so no API key is needed.
      def upload_with_token(token, data, folder: nil, name: nil, accept_rules: false)
        send_file("/storage/signed-upload", token, data, folder, name, accept_rules)
      end

      def list(folder: nil, q: nil, kind: nil, sort: nil, limit: nil, offset: nil)
        query = { "folder" => folder, "q" => q, "kind" => kind, "sort" => sort, "limit" => limit, "offset" => offset }.reject { |_, v| v.nil? }
        path = query.empty? ? "/storage/files" : "/storage/files?#{URI.encode_www_form(query)}"
        raw = call("GET", path)
        { items: raw["items"].map { |r| file(r) }, total: raw["total"], limit: raw["limit"], offset: raw["offset"] }
      end

      def delete(id)
        call("DELETE", "/storage/files/#{URI.encode_www_form_component(id)}")
        nil
      end

      # Puts a file in another folder; its link does not change.
      def move(id, folder)
        file(call("PATCH", "/storage/files/#{URI.encode_www_form_component(id)}", body: JSON.generate("folder" => folder), content_type: "application/json"))
      end

      # A short-lived token for an upload from a browser or an app. Give only the token away, never the key.
      def create_upload_token(folder: nil, max_bytes: nil, ttl_seconds: nil, uses: nil)
        body = { "folder" => folder, "max_bytes" => max_bytes, "ttl_seconds" => ttl_seconds, "uses" => uses }.reject { |_, v| v.nil? }
        r = call("POST", "/storage/upload-tokens", body: JSON.generate(body), content_type: "application/json")
        UploadToken.new(token: r["token"], folder: r["folder"], max_bytes: r["max_bytes"], uses: r["uses"], expires_at: r["expires_at"])
      end

      private

      def call(method, path, body: nil, content_type: nil)
        @client.request(method, path, auth: @client.instance_variable_get(:@api_key), body: body, content_type: content_type)
      end

      def file(r)
        StoredFile.new(id: r["id"], url: Deploypia.url(r["id"], base_url: @client.base_url), size: r["size"], type: r["content_type"],
                       name: r["name"], folder: r["folder"], width: r["width"], height: r["height"], created_at: r["created_at"])
      end

      def send_file(path, auth, data, folder, name, accept_rules)
        name ||= "file"
        boundary = "deploypia#{SecureRandom.hex(12)}"
        parts = []
        parts << field(boundary, "folder", folder) if folder
        parts << field(boundary, "accept_rules", "1") if accept_rules
        parts << field(boundary, "name", name)
        parts << "--#{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"#{name.gsub('"', '')}\"\r\nContent-Type: application/octet-stream\r\n\r\n".b + data.b + "\r\n".b
        body = parts.map(&:b).join + "--#{boundary}--\r\n".b
        file(@client.request("POST", path, auth: auth, body: body, content_type: "multipart/form-data; boundary=#{boundary}"))
      end

      def field(boundary, key, value)
        "--#{boundary}\r\nContent-Disposition: form-data; name=\"#{key}\"\r\n\r\n#{value}\r\n"
      end
    end
  end
end
