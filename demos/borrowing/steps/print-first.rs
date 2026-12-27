fn print_it(s: String) {
    println!("{}", s);
}

fn main() {
    let msg = String::from("hello");
    println!("{}", msg);
    print_it(msg);
}
