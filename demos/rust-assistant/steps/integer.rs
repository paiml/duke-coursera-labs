//! Second try: it compiles. Does it say the right thing?

pub fn mean(values: &[u32]) -> Option<f64> {
    let total: u32 = values.iter().sum();
    Some(f64::from(total / values.len() as u32))
}
