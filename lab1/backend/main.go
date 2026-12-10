package main

import (
	"database/sql"
	"encoding/json"
	"log"
	"net/http"
	"os"
	"time"

	_ "github.com/lib/pq"
)

func main() {
	db, err := sql.Open("postgres", os.Getenv("DATABASE_URL"))
	if err != nil {
		log.Fatal(err)
	}
	for db.Ping() != nil { // ждём, пока поднимется Postgres
		time.Sleep(time.Second)
	}
	if _, err := db.Exec(`CREATE TABLE IF NOT EXISTS visits (id serial PRIMARY KEY, at timestamptz DEFAULT now())`); err != nil {
		log.Fatal(err)
	}

	http.HandleFunc("/api/visit", func(w http.ResponseWriter, r *http.Request) {
		var n int
		err := db.QueryRow(`INSERT INTO visits DEFAULT VALUES RETURNING id`).Scan(&n)
		if err != nil {
			http.Error(w, err.Error(), http.StatusInternalServerError)
			return
		}
		json.NewEncoder(w).Encode(map[string]int{"visits": n})
	})

	log.Println("backend on :8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
