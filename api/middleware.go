package api

import (
	"errors"
	"net/http"
	"strings"

	"github.com/flexGURU/zoezy/token"
	"github.com/gin-gonic/gin"
)

const (
	authorizationHeaderKey     = "authorization"
	ErrorAuthHeaderNotProvided = "authorization header is not provided"
	ErrorInvalidAuthHeader     = "invalid authorization header format"
	ErrorUnsupportedAuthType   = "unsupported authorization type"
	ErrorInvalidToken          = "invalid token"
	AuthorizationTypeBearer    = "bearer"
	AuthorizationPayloadKey    = "authorization_payload"
)

func authMiddleware(tokenMaker token.JWTMaker) gin.HandlerFunc {
	return func(ctx *gin.Context) {

		authorisationHeader := ctx.GetHeader(authorizationHeaderKey)
		if len(authorisationHeader) == 0 {
			ctx.AbortWithStatusJSON(http.StatusUnauthorized, errorResponse(errors.New(ErrorAuthHeaderNotProvided), ErrorAuthHeaderNotProvided))
			return
		}

		fields := strings.Fields(authorisationHeader)
		if len(fields) < 2 {
			ctx.AbortWithStatusJSON(http.StatusUnauthorized, errorResponse(errors.New(ErrorInvalidAuthHeader), ErrorInvalidAuthHeader))
			return
		}

		authorization_type := strings.ToLower(fields[0])
		if authorization_type != AuthorizationTypeBearer {
			ctx.AbortWithStatusJSON(http.StatusUnauthorized, errorResponse(errors.New(ErrorUnsupportedAuthType), ErrorUnsupportedAuthType))
			return
		}

		accessToken := fields[1]
		payload, err := tokenMaker.VerifyToken(accessToken)
		if err != nil {
			ctx.AbortWithStatusJSON(http.StatusUnauthorized, errorResponse(errors.New(ErrorInvalidToken), ErrorInvalidToken))
			return
		}

		ctx.Set(AuthorizationPayloadKey, payload)
		ctx.Next()

	}
}
