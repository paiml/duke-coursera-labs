# The request of one question as a plain prompt, so that the server can give the probability of every token.
{temperature, seed, n_predict: .max_tokens, n_probs: 3, repeat_penalty: 1.0,
 prompt: "<|im_start|>user\n\(.messages[0].content)<|im_end|>\n<|im_start|>assistant\n"}
