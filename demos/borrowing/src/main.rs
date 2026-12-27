fn main() {
    let msg = String::from("hello");
    print_length(&msg);
    println!("{}", msg);
}

fn print_length(s: &String) {
    println!("Length: {}", s.len());
}
