fn main() {
    let mut scores = vec![70, 80, 90];
    let first = &scores[0];
    scores.push(100);
    println!("first is {first}, of {}", scores.len());
}
