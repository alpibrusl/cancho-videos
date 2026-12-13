package main

import "fmt"

func withTax(cents int) int {
	return cents * 121 / 100
}

func main() { fmt.Println(withTax(1000)) }
