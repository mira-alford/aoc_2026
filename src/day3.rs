use itertools::Itertools;
use std::collections::{BTreeSet, HashSet};

fn parse(input: String) -> HashSet<(isize, isize)> {
    HashSet::from_iter(
        input
            .split("\n")
            .map(|line| {
                line.split("")
                    .enumerate()
                    .filter_map(|(i, c)| (c == "#").then_some(i as isize))
                    .collect_vec()
            })
            .enumerate()
            .flat_map(|(y, xs)| xs.into_iter().map(|x| (x, y as isize)).collect_vec()),
    )
}

pub fn part_1(input: String) {
    let points = parse(input);
    let max = points
        .iter()
        .fold((0, 0), |acc, p| (acc.0.max(p.0), acc.1.max(p.1)));
    let count = points.iter().fold(0, |acc, p| {
        let steps = (max.0 - p.0).min(max.1 - p.1);
        acc + (1..=steps)
            .filter(|i| {
                points.contains(&(p.0 + i, p.1 + i))
                    && points.contains(&(p.0 + i, p.1))
                    && points.contains(&(p.0, p.1 + i))
            })
            .count()
    });
    println!("{}", count);
}

pub fn part_2(input: String) {
    let points = parse(input);

    let count = points
        .iter()
        .cartesian_product(points.iter())
        .filter(|(start, end)| start != end)
        .filter(|(start, end)| end.0 > start.0 && end.1 >= start.1)
        .map(|(start, end)| (start, (end.0 - start.0, end.1 - start.1)))
        .filter(|(start, (dx, dy))| points.contains(&(start.0 + dx - dy, start.1 + dy + dx)))
        .filter(|(start, (dx, dy))| points.contains(&(start.0 - dy, start.1 + dx)))
        .count();
    println!("{}", count);
}
