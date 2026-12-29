PATCH {{base_url}}/v1/tickets/{{ticket_id}}/assign
Content-Type: application/json
[Options]
variable: base_url=http://localhost:4000
variable: ticket_id=replace-with-ticket-id
variable: assignee_id=example-user
{
  "assignee_id": "{{assignee_id}}"
}
