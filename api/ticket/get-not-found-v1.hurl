GET {{base_url}}/v1/tickets/hurl-nonexistent
[Options]
variable: base_url=http://localhost:4000
HTTP 404
[Asserts]
jsonpath "$.message" == "ticket not found"
