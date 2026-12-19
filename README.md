# Deploypia Ruby SDK

A Ruby client for Deploypia Storage. It uses the standard library only.

## API Documentation

For the underlying REST API, endpoints and authentication, see the official documentation:

- Examples: https://docs.deploypia.com/storage/api-examples/
- Storage API: https://docs.deploypia.com/storage/overview/

## Features

- File Management: Upload, list, move and delete files in folders.
- Picture Links: Build resized links with width, height, fit and format, with no network call.
- Signed Uploads: Your server makes a short-lived upload token, so the API key never reaches a browser or an app.
- Error Handling: Non-success responses raise `Deploypia::DeploypiaApiError` with the HTTP status and the raw response body.

## API Key

Make an API key in the Deploypia dashboard under Settings, Account keys. It needs developer mode, which asks for a saved card.

## Installation

```bash
gem install deploypia
```

Or in your `Gemfile`:

```ruby
gem "deploypia"
```

## Quick Start

### Initialize the Client

```ruby
require "deploypia"

client = Deploypia.create_client(
  api_key: "your-api-key",
  base_url: "https://www.deploypia.com/api/v1"
)
```

### Upload a File

```ruby
file = client.storage.upload(File.binread("cover.png"), folder: "blog", name: "cover.png")
puts file.id, file.url, file.size, file.type
```

### List, Move and Delete

```ruby
page = client.storage.list(folder: "blog", limit: 20)
client.storage.move(page[:items].first.id, "archive")
client.storage.delete(page[:items].first.id)
```

### Build a Picture Link

```ruby
link = Deploypia.url(file.id, w: 400, h: 300, fit: "cover", format: "webp")
```

### Make an Upload Token

On your server, make a short-lived token and give only the token to the browser or the app.

```ruby
token = client.storage.create_upload_token(folder: "avatars", ttl_seconds: 300).token
# elsewhere, with no key:
client.storage.upload_with_token(token, File.binread("cover.png"))
```

## Error Handling

```ruby
begin
  client.storage.upload("x")
rescue Deploypia::DeploypiaApiError => e
  puts e.status, e.message, e.body
end
```

`402` means no saved card, `428` means the Storage rules are not confirmed, and `413` means the file or the account is over its limit.

## Tests

```bash
bundle install
bundle exec rspec
```

Set `DEPLOYPIA_TEST_KEY` to also run one live smoke test.

## License

MIT
