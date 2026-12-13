package main

import (
	"fmt"
	"os"
	"path/filepath"
)

func main() {
	text, err := os.ReadFile(filepath.Join("reports", os.Args[1]))
	if err != nil {
		fmt.Println("no")
		os.Exit(1)
	}
	fmt.Print(string(text))
}
