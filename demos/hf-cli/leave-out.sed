# The Hub sends this one warning about requests without a token only now and then. The hf command sets its own
# log level, so HF_HUB_VERBOSITY cannot switch it off.
/^Warning: You are sending unauthenticated requests to the HF Hub\. Please set a HF_TOKEN to enable higher rate limits and faster downloads\.$/d
