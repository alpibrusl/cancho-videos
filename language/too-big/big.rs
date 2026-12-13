fn total(price: i64, count: i64) -> i64 {
    price * count
}

fn main() {
    let n: Vec<i64> = std::env::args().skip(1).map(|a| a.parse().unwrap()).collect();
    println!("{}", total(n[0], n[1]));
}
