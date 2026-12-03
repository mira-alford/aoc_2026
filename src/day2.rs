use std::collections::HashMap;

use itertools::Itertools;

fn distance(start: usize, end: usize, length: usize) -> usize {
    if end > start {
        end - start
    } else {
        length - start + end
    }
}

fn to_int(c: char) -> Option<u32> {
    u32::checked_sub(c as u32, 97)
}

pub fn part_1(input: String) {
    let mut mapping = [0; 26];
    "roygbv"
        .chars()
        .filter_map(to_int)
        .enumerate()
        .for_each(|(i, c)| mapping[c as usize] = i);

    let program = "r"
        .chars()
        .chain(input.chars())
        .filter_map(to_int)
        .map(|c| mapping[c as usize]);

    let out = program
        .tuple_windows()
        .map(|(start, end)| distance(start, end, 6))
        .fold(0, |a, b| a + b);

    println!("{}", out);
}

pub fn part_2(input: String) {
    let mut mapping = [0; 26];
    let mut rev_mapping = [0; 6];
    "roygbv"
        .chars()
        .filter_map(to_int)
        .enumerate()
        .for_each(|(i, c)| {
            mapping[c as usize] = i;
            rev_mapping[i] = c as usize;
        });

    let program = (input.chars())
        .filter_map(to_int)
        .map(|c| mapping[c as usize]);

    let mut counts = program.clone().counts();

    let mut new_program = String::new();
    let mut stack = Vec::new();
    stack.push(mapping[to_int('r').unwrap() as usize]);

    while let Some(c) = stack.pop() {
        for pre in 0..5 {
            let pre = ((c as isize - pre).rem_euclid(6)) as usize;
            if counts.get(&pre).is_some_and(|count| *count > 0) {
                new_program.push(char::from_u32(rev_mapping[pre] as u32 + 97).unwrap());
                stack.push(pre);
                counts.entry(pre).and_modify(|v| *v -= 1);
                break;
            }
        }
    }
    // println!("{}", new_program);
    // dbg!(new_program);

    part_1(new_program);
}
