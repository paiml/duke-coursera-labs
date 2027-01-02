//! Third try: no values, no mean; and the division is done in floating point.

pub fn mean(values: &[u32]) -> Option<f64> {
    if values.is_empty() {
        return None;
    }
    let total: u64 = values.iter().map(|&value| u64::from(value)).sum();
    Some(total as f64 / values.len() as f64)
}
