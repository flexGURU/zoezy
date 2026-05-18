-- name: CreateUser :one
INSERT INTO "user" (
  first_name, last_name, email, phone, status, role_type, avatar_url, hashed_password
) VALUES (
  $1, $2, $3, $4, $5, $6, $7, $8
)
RETURNING *;


-- name: GetUserByEmail :one
SELECT * FROM "user" WHERE email = $1 LIMIT 1;

-- name: ListUsers :many
SELECT email, first_name, last_name, email, phone, status, role_type, avatar_url, created_at, updated_at FROM "user" 
ORDER BY created_at DESC 
LIMIT $1 
OFFSET $2;

-- name: UpdateUser :one
UPDATE "user" SET
  first_name = $2,
  last_name = $3,
  email = $4,
  phone = $5,
  status = $6,
  avatar_url = $7,
  updated_at = NOW()
WHERE email = $1
RETURNING *;

-- name: DeleteUser :exec
DELETE FROM "user" WHERE email = $1;