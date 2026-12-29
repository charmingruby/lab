PATCH {{base_url}}/v1/tickets/hurl-nonexistent/assign
Content-Type: application/json
[Options]
variable: base_url=http://localhost:4000
{"assignee_id": "hurl-user"}
HTTP 404
[Asserts]
jsonpath "$.message" == "ticket not found"
