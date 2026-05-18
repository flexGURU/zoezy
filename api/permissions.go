package api

import (
	"errors"
	"net/http"

	"github.com/flexGURU/zoezy/token"
	"github.com/gin-gonic/gin"
)

func RequiredRoles(roles ...string) gin.HandlerFunc {
	return func(ctx *gin.Context) {
		authPayload := ctx.MustGet(AuthorizationPayloadKey).(*token.Payload)

		for _, role := range roles {
			if authPayload.Role == role {
				ctx.Next()
				return
			}
		}

		ctx.AbortWithStatusJSON(http.StatusForbidden, errorResponse(errors.New("Forbidden"), "You don't have permission to access this resource"))

	}
}
