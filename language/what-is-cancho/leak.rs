use std::io::Read;

fn first_byte() -> i32 {
    let Ok(mut f) = std::fs::File::open("notes.txt") else { return -1 };
    let mut b = [0u8];
    let _ = f.read(&mut b);
    b[0] as i32 // f goes out of scope: Rust closes it here
}

fn main() {
    println!("{}", first_byte());
}
