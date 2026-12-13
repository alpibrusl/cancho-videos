fn with_tax(cents: i64) -> i64 {
    cents * 121 / 100
}

fn main() {
    println!("{}", with_tax(1000));
}
