package main

import (
	"context"
	"fmt"
	"log"

	"github.com/tourneyhub/api/internal/config"
	"github.com/tourneyhub/api/internal/db"
)

func main() {
	cfg := config.Load()
	pool, err := db.Connect(context.Background(), cfg.DatabaseURL)

	if err != nil {
		log.Fatal(err)
	}

	defer pool.Close()

	fmt.Println("connected to the database")
}
