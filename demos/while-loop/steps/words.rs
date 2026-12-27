use std::io;

fn main() {
    let mut input = String::new();

    while input.trim() != "stop" {
        println!("Please enter a word:");
        input.clear();
        let read = io::stdin()
            .read_line(&mut input)
            .expect("Failed to read line");
        if read == 0 {
            break; // the input ended
        }
        println!("You entered: {}", input.trim());
    }
    println!("Goodbye!");
}
