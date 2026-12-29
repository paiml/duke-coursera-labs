// Add up the even numbers in a list.
fn sum_even(numbers: &[i32]) -> i32 {
    numbers.iter().filter(|n| *n % 2 == 0).sum()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn adds_only_even_numbers() {
        assert_eq!(sum_even(&[1, 2, 3, 4]), 6);
    }
}
