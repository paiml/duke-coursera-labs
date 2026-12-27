fn lucky_number() -> i32 {
    7
}

fn seconds_in_a_day() -> i32 {
    let hours = 24;
    hours * 60 * 60
}

fn greeting() -> String {
    String::from("Hello, Rust!")
}

fn main() {
    println!("{}", lucky_number());
    println!("{}", seconds_in_a_day());
    println!("{}", greeting());
}
