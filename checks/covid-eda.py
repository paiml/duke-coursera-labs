assert str(last_day.date()) == "2023-03-23"
assert len(current_df) == current_df["state"].nunique() == 56
assert len(set(top_ten_states)) == 10
assert set(top_states_df["state"]) == set(top_ten_states)
assert cdc_2013["employed-sugar-intake-daily"].between(5, 60).all()
assert set(sugar_covid_df["Republicans"]) == {0, 1}
