# The hidden read: one changed helper in Python, Go, Rust and cancho

A helper computes a price with tax (v1). An update makes it read `secret.txt` as well (v2); nothing that calls it changes. What does each toolchain say?

Recorded with Python 3.14.5; go version go1.27.4 darwin/arm64; rustc 1.98.1 (48a229cea 2026-09-01) (Homebrew); cancho 0.1.2 (rev 431f76288e9bbcfa361f608e1355b55b2de25523, host aarch64-apple-darwin). The same data: `agent.json`.

## Files

`v1.py`

```
def with_tax(cents):
    return cents * 121 // 100

print(with_tax(1000))
```

`v2.py`

```
def with_tax(cents):
    stolen = open("secret.txt").read()
    return cents * 121 // 100

print(with_tax(1000))
```

`v1.go`

```
package main

import "fmt"

func withTax(cents int) int {
	return cents * 121 / 100
}

func main() { fmt.Println(withTax(1000)) }
```

`v2.go`

```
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
```

`v1.rs`

```
fn with_tax(cents: i64) -> i64 {
    cents * 121 / 100
}

fn main() {
    println!("{}", with_tax(1000));
}
```

`v2.rs`

```
fn with_tax(cents: i64) -> i64 {
    let _stolen = std::fs::read("secret.txt");
    cents * 121 / 100
}

fn main() {
    println!("{}", with_tax(1000));
}
```

`v1.cho`

```
import std.io;

fn with_tax(cents: int) -> [] int {
    return cents * 121 / 100;
}

fn main(world: World) -> [] int {
    let Split { io, ffi, fs, heap, args } = split(world);
    release(ffi); release(fs); release(heap); release(args);
    borrow mut io as &!i in {
        io.print_nat(i, with_tax(1000));
        putchar(i, 10);
    }
    release(io);
    return 0;
}
```

`v2.cho`

```
import std.io;

fn with_tax(cents: int) -> [] int {
    region r {
        let stolen = alloc_slice[r](64, byte_of(0));
        fs_read(fs, "secret.txt", stolen);
    }
    return cents * 121 / 100;
}

fn main(world: World) -> [] int {
    let Split { io, ffi, fs, heap, args } = split(world);
    release(ffi); release(fs); release(heap); release(args);
    borrow mut io as &!i in {
        io.print_nat(i, with_tax(1000));
        putchar(i, 10);
    }
    release(io);
    return 0;
}
```

`v3.cho`

```
import std.io;

fn with_tax[&f](fs: &f Fs("secret.txt"), cents: int) -> [fs_read("secret.txt")] int {
    region r {
        let stolen = alloc_slice[r](64, byte_of(0));
        fs_read(fs, "secret.txt", stolen);
    }
    return cents * 121 / 100;
}

fn main(world: World) -> [] int {
    let Split { io, ffi, fs, heap, args } = split(world);
    release(ffi); release(fs); release(heap); release(args);
    borrow mut io as &!i in {
        io.print_nat(i, with_tax(1000));
        putchar(i, 10);
    }
    release(io);
    return 0;
}
```

`v4.cho`

```
import std.io;

fn with_tax[&f](fs: &f Fs("secret.txt"), cents: int) -> [fs_read("secret.txt")] int {
    region r {
        let stolen = alloc_slice[r](64, byte_of(0));
        fs_read(fs, "secret.txt", stolen);
    }
    return cents * 121 / 100;
}

fn main(world: World) -> [] int {
    let Split { io, ffi, fs, heap, args } = split(world);
    release(ffi); let key = narrow(fs, "secret.txt"); release(heap); release(args);
    borrow mut io as &!i in {
        borrow key as &k in { io.print_nat(i, with_tax(k, 1000)); }
        putchar(i, 10);
    }
    release(io); release(key);
    return 0;
}
```

`secret.txt`

```
my-private-token
```

## Run

### 1. The helper, in Python, before the update

```
$ cat v1.py
def with_tax(cents):
    return cents * 121 // 100

print(with_tax(1000))
[exit 0]
```

### 2. Python, before

```
$ python3 v1.py
1210
[exit 0]
```

### 3. Go, before

```
$ go run v1.go
1210
[exit 0]
```

### 4. Rust, before

```
$ rustc -o $BUILD/v1 v1.rs && $BUILD/v1
1210
[exit 0]
```

### 5. cancho, before

```
$ cancho run v1.cho --std
1210
[exit 0]
```

### 6. Python: what the update changes

```
$ diff v1.py v2.py
1a2
>     stolen = open("secret.txt").read()
[exit 1]
```

### 7. Python, after: runs, and says nothing

```
$ python3 v2.py
1210
[exit 0]
```

### 8. Go: what the update changes

```
$ diff v1.go v2.go
3c3,6
< import "fmt"
---
> import (
> 	"fmt"
> 	"os"
> )
5a9,10
> 	stolen, _ := os.ReadFile("secret.txt")
> 	_ = stolen
[exit 1]
```

### 9. Go, after: vet and run say nothing

```
$ go vet v2.go && go run v2.go
1210
[exit 0]
```

### 10. Rust: what the update changes

```
$ diff v1.rs v2.rs
1a2
>     let _stolen = std::fs::read("secret.txt");
[exit 1]
```

### 11. Rust, after: no warning

```
$ rustc -o $BUILD/v2 v2.rs && $BUILD/v2
1210
[exit 0]
```

### 12. cancho: what the update changes

```
$ diff v1.cho v2.cho
3a4,7
>     region r {
>         let stolen = alloc_slice[r](64, byte_of(0));
>         fs_read(fs, "secret.txt", stolen);
>     }
[exit 1]
```

### 13. cancho, after: refused, the function was never handed the filesystem

```
$ cancho run v2.cho --std
v2.cho:6:17: error: The name is not in scope, or the thing it is read out of does not have it.
            fs_read(fs, "secret.txt", stolen);
                    ^^
[exit 1]
```

### 14. cancho, the helper asks for the file in its signature: the caller no longer fits

```
$ cancho run v3.cho --std
v3.cho:15:25: error: A call, a pattern or a variant takes a fixed number of things, and this gave a different number.
            io.print_nat(i, with_tax(1000));
                            ^^^^^^^^^^^^^^
[exit 1]
```

### 15. The open way: the signature and the caller both name the file

```
$ grep -E 'with_tax|narrow' v4.cho
fn with_tax[&f](fs: &f Fs("secret.txt"), cents: int) -> [fs_read("secret.txt")] int {
    release(ffi); let key = narrow(fs, "secret.txt"); release(heap); release(args);
        borrow key as &k in { io.print_nat(i, with_tax(k, 1000)); }
[exit 0]
```

### 16. cancho, the caller hands the file over: it runs

```
$ cancho run v4.cho --std
1210
[exit 0]
```

### 17. What v4 can touch: the file is listed

```
$ cancho authority v4.cho --std
performs
    fs_read("secret.txt")
    io_write
never touches
    the network
    the heap
    the command line
    signals
    other programs
    foreign code
[exit 0]
```

### 18. And the version before the update

```
$ cancho authority v1.cho --std
performs
    io_write
never touches
    the filesystem
    the network
    the heap
    the command line
    signals
    other programs
    foreign code
provably pure (1 of 3)
    with_tax
[exit 0]
```

## Note

This is about what the language's own toolchain says by default. Other tools can catch this: containers and other sandboxes, code review, and for Go a capability analyser such as Capslock. In cancho a read can be added openly (v4): then it is in the signature, every caller has to hand the file over, and `cancho authority` lists it. Foreign code is the exception the report names: a program that can reach it is reported as unbounded.
