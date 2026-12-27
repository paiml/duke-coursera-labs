pub fn ticket_price(age: u32) -> u32 {
    if is_child(age) {
        5
    } else {
        12
    }
}

fn is_child(age: u32) -> bool {
    age < 13
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn twelve_is_a_child() {
        assert!(is_child(12));
    }

    #[test]
    fn thirteen_is_not_a_child() {
        assert!(!is_child(13));
    }
}
