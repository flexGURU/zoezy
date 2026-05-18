package main

import (
	"database/sql"
	"log"

	"github.com/flexGURU/zoezy/api"
	db "github.com/flexGURU/zoezy/db/sqlc"
	"github.com/flexGURU/zoezy/utils"
	_ "github.com/lib/pq"
)

func main() {
	config, err := utils.LoadConfig(".")
	if err != nil {
		log.Fatal("cannot load config:", err)
	}

	db_conn, err := sql.Open(config.DBDriver, config.DBSource)
	if err != nil {
		log.Fatal(err)
	}

	store := db.NewStore(db_conn)
	server, err := api.NewServer(config, store)
	if err != nil {
		log.Fatal(err)
	}

	if err := server.Start(config.ServerAddress); err != nil {
		log.Fatal(err)
	}
}
