package main

import (
	"os"

	"github.com/joho/godotenv"
	"github.com/redis/go-redis/v9"
)

func GetRedis() *redis.Client {
	godotenv.Load()
	rurl := os.Getenv("REDIS_URL")

	opt, err := redis.ParseURL(rurl)
	if err != nil {
		panic(err)
	}

	client := redis.NewClient(opt)
	return client
}
