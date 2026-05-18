package api

import (
	db "github.com/flexGURU/zoezy/db/sqlc"
	"github.com/flexGURU/zoezy/token"
	"github.com/flexGURU/zoezy/utils"
	"github.com/gin-gonic/gin"
)

type Server struct {
	config     utils.Config
	store      *db.Store
	router     *gin.Engine
	tokenMaker token.JWTMaker
}

func NewServer(config utils.Config, store *db.Store) (*Server, error) {

	tokenMaker, err := token.NewJWTToken(config.TokenSymmetricKey)
	if err != nil {
		return nil, err
	}

	server := &Server{
		config:     config,
		store:      store,
		tokenMaker: tokenMaker,
	}
	server.setUpRouter()
	return server, nil

}

func (server *Server) setUpRouter() {
	router := gin.Default()

	router.POST("/users/login", server.loginUser)
	router.POST("/create-user", server.createUser)

	authRoutes := router.Group("/").Use(authMiddleware(server.tokenMaker))

	authRoutes.GET("/get-users", RequiredRoles("admin"), server.getUsers)
	authRoutes.GET("/users/:email", server.getUserByEmail)
	authRoutes.DELETE("/users/:id", RequiredRoles("admin"), server.deleteUser)
	server.router = router

}

func (server *Server) Start(address string) error {
	return server.router.Run(address)
}
