use std::sync::{Arc, Mutex};
use std::thread;

fn main() {
    let data = Arc::new(Mutex::new(vec![1, 2, 3]));
    let mut handles = Vec::new();
    for i in 0..3 {
        let data = Arc::clone(&data);
        handles.push(thread::spawn(move || {
            let mut numbers = data.lock().unwrap();
            numbers[i] += 1;
        }));
    }
    for handle in handles {
        handle.join().unwrap();
    }
    println!("{:?}", data.lock().unwrap());
}
