//! The mean of some response times, first try: a method that sounds right.

pub fn mean(values: &[u32]) -> Option<f64> {
    Some(values.iter().average())
}
