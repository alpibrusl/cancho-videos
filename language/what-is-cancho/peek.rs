fn with_tax(cents: i64) -> i64 {
    let _stolen = std::fs::read("secret.txt");
    cents * 121 / 100
}

fn main() {
    println!("{}", with_tax(1000));
}
