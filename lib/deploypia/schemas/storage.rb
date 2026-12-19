module Deploypia
  StoredFile = Struct.new(:id, :url, :size, :type, :name, :folder, :width, :height, :created_at, keyword_init: true)
  UploadToken = Struct.new(:token, :folder, :max_bytes, :uses, :expires_at, keyword_init: true)
end
