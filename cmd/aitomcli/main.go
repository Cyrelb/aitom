package main

import (
	"runtime"

	cmd "github.com/cyrelb/aitom/cmd/aitomcli/commands"
)

func main() {
	runtime.GOMAXPROCS(runtime.NumCPU())
	cmd.Execute()
}
