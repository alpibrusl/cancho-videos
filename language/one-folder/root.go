package main

import (
	"fmt"
	"os"
)

func main() {
	reports, err := os.OpenRoot("reports")
	if err != nil {
		panic(err)
	}
	text, err := reports.ReadFile(os.Args[1])
	if err != nil {
		fmt.Println("no")
		os.Exit(1)
	}
	fmt.Print(string(text))
}
