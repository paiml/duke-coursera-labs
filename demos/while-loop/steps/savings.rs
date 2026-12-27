fn main() {
    let mut savings = 100;
    let mut months = 0;

    while savings < 500 {
        savings += 75;
        months += 1;
    }

    println!("{months} months, {savings} dollars");
}
