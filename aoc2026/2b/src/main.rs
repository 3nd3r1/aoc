use itertools::Itertools;
use std::{cmp::Reverse, fs};

fn solvea(program: Vec<i32>) -> i32 {
    println!("{:?}", program);
    let mut cur = 0;
    let mut ans = 0;

    for m in program {
        if m > cur {
            ans += m - cur;
        } else {
            ans += 6 - cur + m;
        }
        cur = m;
    }
    ans
}

fn solve(mut program: Vec<i32>) -> i32 {
    println!("{:?}", program);
    program.sort_by_key(|&p| (p != 0, Reverse(p)));
    solvea(program)
}

fn main() {
    let input = fs::read_to_string("input.txt").expect("Failed to read input.txt");
    let program: Vec<i32> = input
        .trim()
        .chars()
        .map(|c| match c {
            'r' => 0,
            'o' => 1,
            'y' => 2,
            'g' => 3,
            'b' => 4,
            _ => 5,
        })
        .collect();

    println!("{}", solve(program));
}
