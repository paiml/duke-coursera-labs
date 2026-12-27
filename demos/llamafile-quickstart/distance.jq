# The smallest distance, over the tokens of an answer, between the chosen token and the next one.
[.completion_probabilities[] | (.probs | sort_by(-.prob)) as $p | $p[0].prob - ($p[1].prob // 0)] | min
