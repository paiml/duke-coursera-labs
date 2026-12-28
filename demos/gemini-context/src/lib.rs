//! A binary search tree of words: a sample for one topic of the outline, with the checks it has to pass.

use std::cmp::Ordering;

/// Either empty, or a word with the smaller words on the left and the larger on the right.
#[derive(Default)]
pub struct Tree {
    root: Option<Box<Node>>,
}

struct Node {
    word: String,
    left: Tree,
    right: Tree,
}

impl Node {
    /// A word with nothing on either side.
    fn new(word: &str) -> Box<Self> {
        Box::new(Self {
            word: word.to_string(),
            left: Tree::default(),
            right: Tree::default(),
        })
    }

    /// Smaller words belong on the left, larger ones on the right.
    fn place(&mut self, word: &str) {
        match word.cmp(&self.word) {
            Ordering::Less => self.left.insert(word),
            Ordering::Greater => self.right.insert(word),
            Ordering::Equal => {}
        }
    }
}

impl Tree {
    /// Adds a word; a word that is already there is not added again.
    pub fn insert(&mut self, word: &str) {
        match &mut self.root {
            None => self.root = Some(Node::new(word)),
            Some(node) => node.place(word),
        }
    }

    /// The words in sorted order: left side, the word itself, right side.
    pub fn words(&self) -> Vec<&str> {
        match &self.root {
            None => Vec::new(),
            Some(node) => {
                let mut all = node.left.words();
                all.push(&node.word);
                all.extend(node.right.words());
                all
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::Tree;

    fn tree(words: &[&str]) -> Tree {
        let mut tree = Tree::default();
        words.iter().for_each(|word| tree.insert(word));
        tree
    }

    #[test]
    fn words_come_out_sorted() {
        assert_eq!(
            tree(&["token", "model", "vector"]).words(),
            ["model", "token", "vector"]
        );
    }

    #[test]
    fn a_word_is_stored_once() {
        assert_eq!(tree(&["token", "token"]).words(), ["token"]);
    }

    #[test]
    fn an_empty_tree_has_no_words() {
        assert!(tree(&[]).words().is_empty());
    }
}
