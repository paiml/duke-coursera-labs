fn add(a: i32, b: i32) -> i32 {
    a + b
}

fn subtract(a: i32, b: i32) -> i32 {
    a - b
}

fn main() {
    let (a, b) = (10, 4);
    println!("sum: {}", add(a, b));
    println!("difference: {}", subtract(a, b));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn adds() {
        assert_eq!(add(10, 4), 14);
    }

    #[test]
    fn subtracts() {
        assert_eq!(subtract(10, 4), 6);
    }
}
