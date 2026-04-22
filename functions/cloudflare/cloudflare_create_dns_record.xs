function "cloudflare_create_dns_record" {
  description = "Create a DNS record for a Cloudflare zone"
  input {
    text zone_id { description = "Cloudflare zone ID" }
    text type { description = "DNS record type: A, AAAA, CNAME, MX, TXT, etc." }
    text name { description = "DNS record name (e.g. example.com or sub.example.com)" }
    text content { description = "Record value (IP address, hostname, text, etc.)" }
    int ttl?=1 { description = "Time to live in seconds (1 = automatic, 60-86400)" }
    bool proxied?=false { description = "Whether traffic is proxied through Cloudflare" }
    text comment? { description = "Text annotation for the record" }
  }
  stack {
    var $params {
      value = {
        type: $input.type,
        name: $input.name,
        content: $input.content,
        ttl: $input.ttl,
        proxied: $input.proxied
      }
    }
    var.update $params { value = $params|set_ifnotnull:"comment":$input.comment }

    api.request {
      url = "https://api.cloudflare.com/client/v4/zones/" ~ $input.zone_id ~ "/dns_records"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.CLOUDFLARE_API_TOKEN, "Content-Type: application/json"]
      params = $params
      mock = {
        "creates DNS record successfully": { response: { status: 200, result: { success: true, result: { id: "dns_rec_abc123", type: "A", name: "app.example.com", content: "198.51.100.1", proxied: false, ttl: 1 } } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 200) {
      error_type = "standard"
      error = "Cloudflare API error: " ~ $api_result.response.result
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "creates DNS record successfully" {
    input = { zone_id: "zone123", type: "A", name: "app.example.com", content: "198.51.100.1" }
    expect.to_be_true ($response.success)
    expect.to_not_be_null ($response.result.id)
  }
}