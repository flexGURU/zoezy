package api

import (
	"database/sql"
	"net/http"

	db "github.com/flexGURU/zoezy/db/sqlc"
	"github.com/gin-gonic/gin"
)

type CreateClientRequest struct {
	LeadSource db.NullLeadSourceType `json:"lead_source"`
	Gender     sql.NullString        `json:"gender"`
	Goals      sql.NullString        `json:"goals"`
}

func (server *Server) createClient(ctx *gin.Context, email string) {
	var req CreateClientRequest
	if err := ctx.ShouldBindJSON(&req); err != nil {
		ctx.JSON(http.StatusBadRequest, errorResponse(err, "Invalid Create Client Request"))
		return
	}

	clientParams, err := server.store.GetUserByEmail(ctx, email)
	if err != nil {
		if err == sql.ErrNoRows {
			ctx.JSON(http.StatusNotFound, errorResponse(err, "User not found"))
			return
		}
		ctx.JSON(http.StatusInternalServerError, errorResponse(err, "Failed to get user by email"))
		return
	}

	args := db.CreateClientParams{
		UserID:     clientParams.Email,
		FullName:   clientParams.FullName.String,
		LeadSource: req.LeadSource,
		Gender:     req.Gender,
		Goals:      req.Goals,
	}

	client, err := server.store.CreateClient(ctx, args)
	if err != nil {
		ctx.JSON(http.StatusInternalServerError, errorResponse(err, "Failed to create client"))
		return
	}

	ctx.JSON(http.StatusOK, client)

}
