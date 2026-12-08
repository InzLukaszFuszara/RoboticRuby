// With the mujoco feature on Linux and macOS, embed MUJOCO_DYNAMIC_LINK_DIR as a runtime
// search path, so Ruby can load the extension without LD_LIBRARY_PATH.
fn main() {
    println!("cargo::rerun-if-env-changed=MUJOCO_DYNAMIC_LINK_DIR");
    let os = std::env::var("CARGO_CFG_TARGET_OS").unwrap_or_default();
    if std::env::var_os("CARGO_FEATURE_MUJOCO").is_some()
        && (os == "linux" || os == "macos")
        && let Ok(dir) = std::env::var("MUJOCO_DYNAMIC_LINK_DIR")
    {
        println!("cargo::rustc-link-arg=-Wl,-rpath,{dir}");
    }
}
