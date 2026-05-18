-- name: CreateClient :one
INSERT INTO client (
  user_id, full_name, lead_source, gender, goals
) VALUES (
  $1, $2, $3, $4, $5
)
RETURNING *;

-- name: GetClientByID :one
SELECT * FROM client WHERE id = $1 LIMIT 1;

-- name: GetClientByUserID :one
SELECT * FROM client WHERE user_id = $1 LIMIT 1;

-- name: ListClients :many
SELECT * FROM client
ORDER BY created_at DESC
LIMIT $1
OFFSET $2;

-- name: UpdateClient :one
UPDATE client SET
  full_name   = $2,
  lead_source = $3,
  gender      = $4,
  goals       = $5,
  updated_at  = NOW()
WHERE id = $1
RETURNING *;

-- name: DeleteClient :exec
DELETE FROM client WHERE id = $1;
