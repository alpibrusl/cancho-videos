# cancho quick start: write, run, ask what it can touch, and see a refusal

Install: `curl -fsSL https://raw.githubusercontent.com/alpibrusl/cancho/main/scripts/install.sh | sh` (Linux x86-64 or aarch64, macOS on Apple silicon; building a program needs clang 15 or newer). In this recording HOME is an empty temporary folder, and its `.local/bin` is on PATH.

Recorded with cancho 0.1.2 (rev 431f76288e9bbcfa361f608e1355b55b2de25523, host aarch64-apple-darwin). The same data: `agent.json`.

## Files

`greet.cho`

```
import std.io;

fn greet[&i, &r](io: &!i Io, name: &r [byte]) -> [io_write] int {
    io.write_all(io, "Hello, ");
    return io.write_all(io, name);
}

fn main(world: World) -> [] int {
    let Split { io, ffi, fs, heap, args } = split(world);
    release(ffi); release(fs); release(heap); release(args);

    borrow mut io as &!i in {
        greet(i, "cancho");
    }
    release(io);
    return 0;
}
```

`silent.cho`

```
import std.io;

fn greet[&i, &r](io: &!i Io, name: &r [byte]) -> [] int {
    io.write_all(io, "Hello, ");
    return io.write_all(io, name);
}

fn main(world: World) -> [] int {
    let Split { io, ffi, fs, heap, args } = split(world);
    release(ffi); release(fs); release(heap); release(args);

    borrow mut io as &!i in {
        greet(i, "cancho");
    }
    release(io);
    return 0;
}
```

## Run

### 1. Install, into an empty home folder with .local/bin on the PATH

```
$ curl -fsSL https://raw.githubusercontent.com/alpibrusl/cancho/main/scripts/install.sh | sh
installed cancho 431f76288e9bbcfa361f608e1355b55b2de25523 to $HOME/.local/bin/cancho
[exit 0]
```

### 2. The version

```
$ cancho --version
cancho 0.1.2 (rev 431f76288e9bbcfa361f608e1355b55b2de25523, host aarch64-apple-darwin)
[exit 0]
```

### 3. A whole program

```
$ cat greet.cho
import std.io;

fn greet[&i, &r](io: &!i Io, name: &r [byte]) -> [io_write] int {
    io.write_all(io, "Hello, ");
    return io.write_all(io, name);
}

fn main(world: World) -> [] int {
    let Split { io, ffi, fs, heap, args } = split(world);
    release(ffi); release(fs); release(heap); release(args);

    borrow mut io as &!i in {
        greet(i, "cancho");
    }
    release(io);
    return 0;
}
[exit 0]
```

### 4. Run it

```
$ cancho run greet.cho --std
Hello, cancho
[exit 0]
```

### 5. Ask what it can touch, without running it

```
$ cancho authority greet.cho --std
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
[exit 0]
```

### 6. Claim that greet touches nothing

```
$ diff greet.cho silent.cho
3c3
< fn greet[&i, &r](io: &!i Io, name: &r [byte]) -> [io_write] int {
---
> fn greet[&i, &r](io: &!i Io, name: &r [byte]) -> [] int {
[exit 1]
```

### 7. The compiler refuses

```
$ cancho check silent.cho --std
silent.cho:3:1: error: Every effect a function's body performs appears in its row, and a function performs what the capability it was lent authorises.
    fn greet[&i, &r](io: &!i Io, name: &r [byte]) -> [] int {
    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
[exit 1]
```

### 8. The same refusal, as data

```
$ cancho check silent.cho --std --output json
{
  "refused": [
    {
      "rule": "effect-not-declared",
      "message": "Every effect a function's body performs appears in its row, and a function performs what the capability it was lent authorises.",
      "explanation": "Every effect a function's body performs appears in its row, and a function performs what the capability it was lent authorises.",
      "position": { "file": "silent.cho", "line": 3, "column": 1 }
    }
  ]
}
[exit 1]
```

## Note

`silent.cho` is `greet.cho` with one change: the row of `greet` says `[]` where it said `[io_write]`. Match on the rule tag in `--output json`, not on the sentence. `cancho agent-guidelines` prints the one page for writing cancho.
