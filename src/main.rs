fn main() {
    build_hunter::cli::run(std::env::args_os().skip(1));
}
