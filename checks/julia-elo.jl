@assert fighter1.rating == 1475 && fighter2.rating == 1525
strong, weak = Fighter("a", 1900), Fighter("b", 1500)
update_ratings!(strong, weak, "win")
@assert isapprox(strong.rating, 1900 + 50 / 11) && strong.rating + weak.rating == 3400
even1, even2 = Fighter("a", 1500), Fighter("b", 1500)
update_ratings!(even1, even2, "draw")
@assert even1.rating == even2.rating == 1500
println("ok facts")
