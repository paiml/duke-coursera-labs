"""Elo ratings for fighters."""

K = 50  # The largest change of a rating in one match. You can adjust it.
SCORES = {"win": 1, "draw": 0.5, "loss": 0}


class Fighter:
    """A fighter with an Elo rating."""

    def __init__(self, name, rating=1500):
        self.name = name
        self.rating = rating

    def __str__(self):
        return f"Name: {self.name}, Rating: {self.rating:.1f}"

    def expected_score(self, opponent):
        """The score that this fighter is expected to reach, between 0 and 1."""
        return 1 / (1 + 10 ** ((opponent.rating - self.rating) / 400))

    def update_rating(self, opponent, result):
        """Update both fighters from the ratings before the match.

        What one fighter gains, the other one loses.
        """
        change = K * (SCORES[result] - self.expected_score(opponent))
        self.rating += change
        opponent.rating -= change


def main():
    """Create two fighters and simulate a match."""
    fighter1 = Fighter("Conor McGregor")
    fighter2 = Fighter("Khabib Nurmagomedov")

    print("Ratings before the match")
    print(fighter1)
    print(fighter2)

    fighter1.update_rating(fighter2, "loss")

    print(f"Winner: {fighter2.name}")
    print("Ratings after the match")
    print(fighter1)
    print(fighter2)


if __name__ == "__main__":
    main()
