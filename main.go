package main

import (
	"context"
	"fmt"
)

func main() {

	ctx := context.Background()

	client := GetRedis()
	defer client.Close()
	err := client.Set(ctx, "mystr", "Ved Badadhe", 0).Err()
	if err != nil {
		panic(err)
	}

	val, err := client.Get(ctx, "mystr").Result()
	if err != nil {
		panic(err)
	}
	// client.Remove(ctx, "mystr")
	fmt.Println("mystr", val)

}
