fn main() {
    let msg = String::from("hello");
    add_exclamation(&msg);
    println!("{}", msg);
}

fn add_exclamation(s: &String) {
    s.push_str("!");
}
