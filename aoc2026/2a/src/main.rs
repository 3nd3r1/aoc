use std::fs;

fn solve(program: Vec<i32>) -> i32 {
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
