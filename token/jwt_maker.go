package token

import (
	"time"
)

type JWTMaker interface {
	CreateToken(username string, role string, duration time.Duration) (string, error)

	VerifyToken(token string) (*Payload, error)
}
