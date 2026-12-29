POST {{base_url}}/v1/tickets/
Content-Type: application/json
[Options]
variable: base_url=http://localhost:4000
{
  "title": "Hurl ticket",
  "description": "Executable API documentation",
  "priority": "high"
}
HTTP 201
[Captures]
ticket_id: jsonpath "$.id"
[Asserts]
jsonpath "$.id" isString

PATCH {{base_url}}/v1/tickets/{{ticket_id}}/assign
Content-Type: application/json
{
  "assignee_id": "hurl-user"
}
HTTP 204

GET {{base_url}}/v1/tickets/{{ticket_id}}
HTTP 200
[Asserts]
jsonpath "$.id" == "{{ticket_id}}"
jsonpath "$.title" == "Hurl ticket"
jsonpath "$.priority" == "high"
jsonpath "$.status" == "in_progress"
jsonpath "$.assignee_id" == "hurl-user"
