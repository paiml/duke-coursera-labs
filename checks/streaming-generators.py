assert len(list(AttackStream().get_attacks(3, 0))) == 3
assert next(stream) in ("kimura", "ankle_lock", "triangle")
