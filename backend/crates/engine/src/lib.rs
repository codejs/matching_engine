//! Core matching engine: order book data structures and matching logic.

use serde::{Deserialize, Serialize};

/// Engine crate version.
pub const VERSION: &str = env!("CARGO_PKG_VERSION");

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Side {
    Buy,
    Sell,
}

/// Placeholder order book; matching logic to be implemented.
#[derive(Debug, Default)]
pub struct OrderBook {
    pub symbol: String,
}

impl OrderBook {
    pub fn new(symbol: impl Into<String>) -> Self {
        Self {
            symbol: symbol.into(),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn creates_book() {
        let book = OrderBook::new("AAPL");
        assert_eq!(book.symbol, "AAPL");
    }
}
