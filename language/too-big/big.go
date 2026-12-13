package main

import (
	"fmt"
	"os"
	"strconv"
)

func total(price, count int) int { return price * count }

func main() {
	price, _ := strconv.Atoi(os.Args[1])
	count, _ := strconv.Atoi(os.Args[2])
	fmt.Println(total(price, count))
}
