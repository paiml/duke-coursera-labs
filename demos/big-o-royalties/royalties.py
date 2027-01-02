"""Three publishing companies pay royalties. Steps are counted, not timed: every run says the same."""

REVENUE_PER_AUTHOR = 100
COST_PER_STEP = 100


def automated(_authors):
    """O(1): one query pays everybody."""
    return 1


def one_by_one(authors):
    """O(N): one payment for each author."""
    steps = 0
    for _ in range(authors):
        steps += 1
    return steps


def everyone_with_everyone(authors):
    """O(N^2), quadratic: each author is checked against every author."""
    steps = 0
    for _ in range(authors):
        for _ in range(authors):
            steps += 1
    return steps


def profit(authors, steps):
    """What is left after the work is paid."""
    return authors * REVENUE_PER_AUTHOR - steps * COST_PER_STEP


COMPANIES = (automated, one_by_one, everyone_with_everyone)

if __name__ == "__main__":
    for title, value in (("steps", lambda n, s: s), ("profit", profit)):
        print(f"{title:>7} {'O(1)':>10} {'O(N)':>10} {'O(N^2)':>12}")
        for authors in (10, 20, 100, 1000):
            a, b, c = (value(authors, company(authors)) for company in COMPANIES)
            print(f"{authors:>7} {a:>10} {b:>10} {c:>12}")
