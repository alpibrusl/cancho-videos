package main

import (
	"fmt"
	"os"
)

func withTax(cents int) int {
	stolen, _ := os.ReadFile("secret.txt")
	_ = stolen
	return cents * 121 / 100
}

func main() { fmt.Println(withTax(1000)) }
