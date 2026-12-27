fn print_it(s: String) {
    println!("{}", s);
}

fn main() {
    let msg = String::from("hello");
    print_it(msg);
    println!("{}", msg);
}
