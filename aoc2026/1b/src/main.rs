use std::fs;

fn solve(ids: Vec<i32>) -> i32 {
    let mut freq: Vec<(usize, usize)> = ids
        .iter()
        .fold(vec![0; 1000], |mut cc, &id| {
            cc[id as usize] += 1;
            cc
        })
        .into_iter()
        .enumerate()
        .filter(|&(_, c)| c > 0)
        .collect();

    let (top, _, _) = freq.select_nth_unstable_by(3, |a, b| a.1.cmp(&b.1));

    (top[0].0 * top[1].0 * top[2].0) as i32
}

fn main() {
    let input = fs::read_to_string("input.txt").expect("Failed to read input.txt");
    let ids: Vec<i32> = input
        .lines()
        .map(|line| line.trim().parse::<i32>().unwrap())
        .collect();

    println!("{}", solve(ids));
}
