POST {{base_url}}/v1/tickets/
Content-Type: application/json
[Options]
variable: base_url=http://localhost:4000
{"title": "Hurl ticket", "description": "Invalid priority", "priority": "invalid"}
HTTP 422
[Asserts]
jsonpath "$.message" == "invalid ticket priority"
