fn main() {
    let prices = [250, 1200, 99];
    let i: usize = std::env::args().nth(1).unwrap().parse().unwrap();
    println!("{}", prices[i]);
}
