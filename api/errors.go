package api

import "github.com/gin-gonic/gin"

func errorResponse(err error, message string) gin.H {
	return gin.H{"error": err.Error(), "message": message}
}
