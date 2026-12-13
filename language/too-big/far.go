package main

import (
	"fmt"
	"os"
	"strconv"
)

func main() {
	prices := []int{250, 1200, 99}
	i, _ := strconv.Atoi(os.Args[1])
	fmt.Println(prices[i])
}
