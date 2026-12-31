use std::thread;

fn main() {
    let mut data = vec![1, 2, 3];
    let mut handles = Vec::new();
    for i in 0..3 {
        handles.push(thread::spawn(move || {
            data[i] += 1;
        }));
    }
    for handle in handles {
        handle.join().unwrap();
    }
    println!("{data:?}");
}
