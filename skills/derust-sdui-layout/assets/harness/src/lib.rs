//! Compila o kit e as telas de exemplo da skill para validar qualquer mudança neles:
//! `cargo test` e `cargo clippy --all-targets -- -D warnings` nesta pasta.
#[path = "../../example_screens.rs"]
pub mod example_screens;
#[path = "../../design_kit.rs"]
pub mod kit;
