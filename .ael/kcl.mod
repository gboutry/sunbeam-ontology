[package]
name = "sunbeam_ontology"
edition = "v0.13.3"
version = "0.1.0"

[dependencies]
ael = { path = ".gen/ael" }
packs = { path = ".gen/packs" }

[ael]
ignore = ["prism/prism.config.ts", "prism/payload/prism.config.ts"]
