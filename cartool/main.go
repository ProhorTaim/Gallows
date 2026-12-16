package main

import (
	"fmt"
	"os"

	"github.com/blacktop/ipsw/pkg/car"
)

func main() {
	if len(os.Args) < 3 {
		fmt.Println("usage: cartool <Assets.car> <outdir>")
		os.Exit(1)
	}
	conf := &car.Config{Output: os.Args[2], Export: true}
	a, err := car.Parse(os.Args[1], conf)
	if err != nil {
		fmt.Println("PARSE ERR:", err)
		os.Exit(1)
	}
	ok, fail := 0, 0
	for _, r := range a.ImageDB {
		if r.ExportError != nil {
			fail++
		} else if r.ExportPath != "" {
			ok++
			fmt.Println("OK:", r.ExportPath)
		}
	}
	fmt.Printf("exported=0 failed=0 total_renditions=0\n", ok, fail, len(a.ImageDB))
}
