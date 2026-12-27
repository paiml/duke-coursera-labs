# True when the answer to the plain prompt ($p) is the answer to the chat request ($c).
($p[0].content | sub("<[|]im_end[|]>$"; "")) == $c[0].choices[0].message.content
