package main

import (
	"fmt"
	"os"
)

func firstByte() int {
	f, err := os.Open("notes.txt") // f is never closed
	if err != nil {
		return -1
	}
	b := make([]byte, 1)
	f.Read(b)
	return int(b[0])
}

func main() {
	fmt.Println(firstByte())
}
