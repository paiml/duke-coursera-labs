fn main() {
    let mut msg = String::from("hi");
    add_exclamation(&mut msg);
}

fn add_exclamation(s: &mut String) {
    s.push_str("!");
}
