use itertools::Itertools;

pub fn part_1(input: String) {
    let nums = input
        .split("\n")
        .map(str::parse::<i32>)
        .filter_map(Result::ok)
        .counts()
        .into_iter()
        .sorted_by_key(|(_, f)| *f)
        .rev()
        .take(3)
        .map(|(a, _)| a)
        .fold(1, |a, b| a * b);
    println!("{}", nums);
}

pub fn part_2(input: String) {
    let nums = input
        .split("\n")
        .map(str::parse::<i32>)
        .filter_map(Result::ok)
        .counts()
        .into_iter()
        .sorted_by_key(|(_, f)| *f)
        .take(3)
        .map(|(a, _)| a)
        .fold(1, |a, b| a * b);
    println!("{}", nums);
}
