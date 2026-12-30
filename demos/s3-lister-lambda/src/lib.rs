//! Core handlers and IAM policy checks for the S3 bucket-lister Lambda demo.
use std::collections::HashSet;

pub struct IncomingMessage {
    pub command: String,
}
pub type Request = IncomingMessage;
pub struct OutgoingMessage {
    pub req_id: String,
    pub msg: String,
}
pub struct Response {
    pub buckets: Vec<String>,
}
pub trait BucketLister {
    fn list_buckets(&self) -> Result<Vec<String>, String>;
}
pub fn handle_greeting(req_id: &str, event: IncomingMessage, hello: bool) -> OutgoingMessage {
    let p = if hello { "Hello" } else { "Command" };
    OutgoingMessage {
        req_id: req_id.into(),
        msg: format!("{p} {}.", event.command),
    }
}
pub fn request_ids_unique(responses: &[OutgoingMessage]) -> bool {
    let ids: HashSet<&str> = responses.iter().map(|r| r.req_id.as_str()).collect();
    ids.len() == responses.len() && !ids.contains("")
}
pub fn format_bucket_count(count: usize) -> String {
    format!("found {count} buckets")
}
pub fn handle_list_command<L: BucketLister>(lister: &L, req: Request) -> Result<Response, String> {
    if req.command != "list" {
        return Err(format!("unknown command: {}", req.command));
    }
    Ok(Response {
        buckets: lister.list_buckets()?,
    })
}
const POLICY: &str = r#"{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Action":"s3:ListAllMyBuckets","Resource":"*"}]}"#;
pub fn validate_s3_list_policy(policy_json: &str) -> Result<(), &'static str> {
    let (mut out, mut s, mut e) = (String::with_capacity(policy_json.len()), false, false);
    for ch in policy_json.chars() {
        match (s, e, ch) {
            (true, true, _) => (e = false, out.push(ch)).1,
            (true, false, '\\') => (e = true, out.push(ch)).1,
            (true, false, '"') => (s = false, out.push(ch)).1,
            (true, false, _) => out.push(ch),
            (false, _, c) if c.is_ascii_whitespace() => {}
            (false, _, c) => (s = c == '"', out.push(c)).1,
        }
    }
    (!s && out == POLICY)
        .then_some(())
        .ok_or("policy must allow only s3:ListAllMyBuckets on *")
}
#[cfg(test)]
mod tests {
    use super::*;
    impl BucketLister for Result<Vec<String>, String> {
        fn list_buckets(&self) -> Result<Vec<String>, String> {
            self.clone()
        }
    }
    #[test]
    fn handlers_and_policy_invariants() {
        let m = |c: &str| IncomingMessage { command: c.into() };
        let a = handle_greeting("1", m("hi"), false);
        let b = handle_greeting("2", m("hi"), true);
        assert!(a.msg == "Command hi." && b.msg == "Hello hi." && request_ids_unique(&[a, b]));
        let (x, y) = (
            handle_greeting("x", m("hi"), false),
            handle_greeting("x", m("hi"), true),
        );
        assert!(!request_ids_unique(&[x, y]) && format_bucket_count(2) == "found 2 buckets");
        let ok: Result<Vec<String>, String> = Ok(vec!["course-data".into(), "course-logs".into()]);
        let got = handle_list_command(&ok, m("list")).unwrap();
        assert!(got.buckets == ["course-data", "course-logs"]);
        assert!(handle_list_command(&ok, m("delete")).err().unwrap() == "unknown command: delete");
        let err: Result<Vec<String>, String> = Err("down".into());
        assert!(handle_list_command(&err, m("list")).err().unwrap() == "down");
        assert!(validate_s3_list_policy(include_str!("../policy.json")).is_ok());
        let w = |s| format!(r#"{{"Version":"2012-10-17","Statement":[{s}]}}"#);
        let two = r#"{"Effect":"Allow","Action":"s3:ListAllMyBuckets","Resource":"*"},{"Effect":"Allow","Action":"iam:*","Resource":"*"}"#;
        let bad = [
            w(r#"{"Effect":"Allow","Action":["*"],"Resource":"*"}"#),
            w(r#"{"Effect":"Allow","Action":"s3: List All My Buckets","Resource":"*"}"#),
            w(r#"{"Effect":"Deny","Action":"s3:ListAllMyBuckets","Resource":"*"}"#),
            w(two),
            w(r#"{"Effect":"Allow","Action":"\"escaped","Resource":"*"}"#),
            r#"{"unterminated"#.into(),
        ];
        assert!(bad.iter().all(|p| validate_s3_list_policy(p).is_err()));
    }
}
