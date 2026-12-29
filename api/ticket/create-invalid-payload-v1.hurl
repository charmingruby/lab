POST {{base_url}}/v1/tickets/
Content-Type: application/json
[Options]
variable: base_url=http://localhost:4000
{"title": "Missing fields"}
HTTP 400
