createdb:
	docker exec -it zoezy createdb --username=administrator --owner=administrator zoezy_db 

dropdb:
	docker exec -it zoezy dropdb --username=administrator zoezy_db

postgres:
	docker run --name zoezy -e POSTGRES_USER=administrator -e POSTGRES_PASSWORD=admin -p 5432:5432 -d postgres:18-alpine

migrate_up:
	migrate -path db/migrations -database "postgres://administrator:admin@localhost:5432/zoezy_db?sslmode=disable" up

migrate_down:
	migrate -path db/migrations -database "postgres://administrator:admin@localhost:5432/zoezy_db?sslmode=disable" down

migrate_version:
	migrate -path db/migrations -database "postgres://administrator:admin@localhost:5432/zoezy_db?sslmode=disable" version

migrate_force:
	migrate -path db/migrations -database "postgres://administrator:admin@localhost:5432/zoezy_db?sslmode=disable" force 1

sqlc:
	sqlc generate

server:
	go run main.go

migrate_create:
	migrate create -ext sql -dir db/migrations -seq init_schema
.PHONY: createdb dropdb postgres migrate_up migrate_down migrate_version migrate_force server