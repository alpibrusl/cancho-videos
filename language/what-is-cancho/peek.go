package main

import (
	"fmt"
	"os"
)

func withTax(cents int) int {
	os.ReadFile("secret.txt")
	return cents * 121 / 100
}

func main() {
	fmt.Println(withTax(1000))
}
