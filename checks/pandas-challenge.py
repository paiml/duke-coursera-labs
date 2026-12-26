assert "both" not in df.columns and "mf-life-expectancy" in df.columns
assert len(df_fifty) == 50 and usa["country"] == "United States"
labels = [text for text in g.texts if text.get_text() == "United States"]
assert [label.xy for label in labels] == [(usa["mf-life-expectancy"], usa["happiness2021"])]
assert df_fifty[["mf-life-expectancy", "happiness2021"]].corr().iloc[0, 1] > 0
