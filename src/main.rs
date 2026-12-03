mod day1;
mod day2;
mod day3;

use std::time::Instant;

use clap::Parser;

#[derive(Parser, Debug)]
#[command(version, about, long_about = None)]
struct Args {
    #[arg(short, long)]
    day: u32,

    #[arg(short, long, default_value = "./test_input")]
    input: String,

    #[arg(short, long, default_value_t = 1)]
    part: u32,
}

fn main() {
    let args = Args::parse();
    let input = std::fs::read_to_string(args.input).expect("Invalid Path");
    let now = Instant::now();
    match (args.day, args.part) {
        (1, 1) => day1::part_1(input),
        (1, 2) => day1::part_2(input),
        (2, 1) => day2::part_1(input),
        (2, 2) => day2::part_2(input),
        (3, 1) => day3::part_1(input),
        (3, 2) => day3::part_2(input),
        _ => panic!("Invalid Day"),
    };
    let elapsed = now.elapsed();
    println!("Elapsed: {:.2?}", elapsed);
}
