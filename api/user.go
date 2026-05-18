package api

import (
	"database/sql"
	"errors"
	"net/http"

	db "github.com/flexGURU/zoezy/db/sqlc"
	"github.com/flexGURU/zoezy/token"
	"github.com/flexGURU/zoezy/utils"
	"github.com/gin-gonic/gin"
	"github.com/lib/pq"
)

type LoginUserRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required,min=6"`
}

type LoginUserResponse struct {
	AccessToken string  `json:"access_token"`
	User        db.User `json:"user"`
}

func (server *Server) loginUser(ctx *gin.Context) {
	var req LoginUserRequest
	if err := ctx.ShouldBindJSON(&req); err != nil {
		ctx.JSON(http.StatusBadRequest, errorResponse(err, "Invalid Login Request"))
		return
	}

	user, err := server.store.GetUserByEmail(ctx, req.Email)
	if err != nil {
		if err == sql.ErrNoRows {
			ctx.JSON(http.StatusUnauthorized, errorResponse(err, "User not found"))
			return
		}
		ctx.JSON(http.StatusInternalServerError, errorResponse(err, "Failed to get user by email"))
		return
	}

	if err := utils.CheckPasswordHash(req.Password, user.HashedPassword); err != nil {
		ctx.JSON(http.StatusUnauthorized, errorResponse(err, "Incorrect password"))
		return
	}
	accessToken, err := server.tokenMaker.CreateToken(req.Email, string(user.RoleType), server.config.AccessTokenDuration)
	if err != nil {
		ctx.JSON(http.StatusInternalServerError, errorResponse(err, "Failed to create access token"))
		return
	}

	ctx.JSON(http.StatusOK, LoginUserResponse{
		AccessToken: accessToken,
		User: db.User{
			ID:        user.ID,
			FirstName: user.FirstName,
			LastName:  user.LastName,
			Email:     user.Email,
			Phone:     user.Phone,
			Status:    user.Status,
			AvatarUrl: user.AvatarUrl,
			RoleType:  user.RoleType,
		},
	})

}

type createUserRequest struct {
	FirstName string `json:"first_name" binding:"required"`
	LastName  string `json:"last_name" binding:"required"`
	Email     string `json:"email" binding:"required,email"`
	Phone     string `json:"phone" binding:"required"`
	Status    string `json:"status" binding:"required,oneof=active inactive suspended prospect"`
	RoleType  string `json:"role_type" binding:"required,oneof=admin client"`
	AvatarUrl string `json:"avatar_url"`
	Password  string `json:"password" binding:"required,min=6"`
}

func (server *Server) createUser(ctx *gin.Context) {

	var req createUserRequest
	if err := ctx.ShouldBindJSON(&req); err != nil {
		ctx.JSON(http.StatusBadRequest, errorResponse(err, "Invalid request body"))
		return
	}

	hashedPassword, err := utils.HashPassword(req.Password)
	if err != nil {
		ctx.JSON(http.StatusInternalServerError, errorResponse(err, "Failed to hash password"))
		return
	}

	args := db.CreateUserParams{
		FirstName:      req.FirstName,
		LastName:       req.LastName,
		Email:          req.Email,
		Phone:          req.Phone,
		Status:         db.UserStatus(req.Status),
		RoleType:       db.RoleType(req.RoleType),
		AvatarUrl:      sql.NullString{String: req.AvatarUrl, Valid: req.AvatarUrl != ""},
		HashedPassword: hashedPassword,
	}

	user, err := server.store.CreateUser(ctx, args)
	if err != nil {

		if pqErr, ok := err.(*pq.Error); ok {
			switch pqErr.Code.Name() {
			case "unique_violation":
				ctx.JSON(http.StatusConflict, errorResponse(err, "Email already exists"))
				return
			}
		}
		ctx.JSON(http.StatusInternalServerError, errorResponse(err, "Failed to create user"))
		return
	}

	ctx.JSON(http.StatusOK, user)
}

type getUsersRequest struct {
	PageID   int32 `form:"page_id" binding:"min=1"`
	PageSize int32 `form:"page_size" binding:"min=5,max=100"`
}

func (server *Server) getUsers(ctx *gin.Context) {

	var req getUsersRequest
	if err := ctx.ShouldBindQuery(&req); err != nil {
		ctx.JSON(http.StatusBadRequest, errorResponse(err, "Invalid query parameters"))
		return
	}

	args := db.ListUsersParams{
		Limit:  req.PageSize,
		Offset: (req.PageID - 1) * req.PageSize,
	}

	users, err := server.store.ListUsers(ctx, args)
	if err != nil {
		ctx.JSON(http.StatusInternalServerError, errorResponse(err, "Failed to list users"))
		return
	}

	authPayload := ctx.MustGet(AuthorizationPayloadKey).(*token.Payload)

	if authPayload.Role == "client" {
		ctx.JSON(http.StatusUnauthorized, errorResponse(errors.New("Forbidden"), "You don't have permission to access this resource"))
		return
	}

	ctx.JSON(http.StatusOK, users)
}

type getUserByEmailRequest struct {
	Email string `uri:"email" binding:"required,email"`
}

func (server *Server) getUserByEmail(ctx *gin.Context) {
	var req getUserByEmailRequest

	if err := ctx.ShouldBindUri(&req); err != nil {
		ctx.JSON(http.StatusBadRequest, errorResponse(err, "Invalid email parameter"))
		return
	}

	user, err := server.store.GetUserByEmail(ctx, req.Email)
	if err != nil {
		if err == sql.ErrNoRows {
			ctx.JSON(http.StatusNotFound, errorResponse(err, "User not found"))
			return
		}
		ctx.JSON(http.StatusInternalServerError, errorResponse(err, "Failed to get user by email"))
		return
	}

	authPayload := ctx.MustGet(AuthorizationPayloadKey).(*token.Payload)

	if authPayload.Role == "client" && authPayload.Username != req.Email {
		ctx.JSON(http.StatusForbidden, errorResponse(errors.New("Forbidden"), "You don't have permission to access this resource"))
		return
	}

	ctx.JSON(http.StatusOK, user)
}

type deleteUserRequest struct {
	ID int32 `uri:"id" binding:"required"`
}

func (server *Server) deleteUser(ctx *gin.Context) {
	var req deleteUserRequest
	if err := ctx.ShouldBindUri(&req); err != nil {
		ctx.JSON(http.StatusBadRequest, errorResponse(err, "Invalid user ID parameter"))
		return
	}

	err := server.store.DeleteUser(ctx, req.ID)
	if err != nil {
		if err == sql.ErrNoRows {
			ctx.JSON(http.StatusNotFound, errorResponse(err, "User not found"))
			return
		}
		ctx.JSON(http.StatusInternalServerError, errorResponse(err, "Failed to delete user"))
		return
	}

	ctx.JSON(http.StatusOK, gin.H{"status": "deleted"})
}
