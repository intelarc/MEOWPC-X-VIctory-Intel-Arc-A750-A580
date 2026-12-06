#[path = "../build_support/shader_sources.rs"]
mod shader_sources;

#[test]
fn missing_replacement_sources_are_an_error() {
    let root = std::env::temp_dir().join(format!(
        "larp-build-test-{}-{}",
        std::process::id(),
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .expect("system clock after Unix epoch")
            .as_nanos()
    ));
    std::fs::create_dir_all(&root).expect("temporary test directory");
    let missing = root.join("missing-replacement-sources");
    let error = shader_sources::source_files(&missing).unwrap_err();
    let _ = std::fs::remove_dir_all(&root);
    assert!(error.contains("cannot read replacement shader sources"));
    assert!(error.contains(&*missing.to_string_lossy()));
}
