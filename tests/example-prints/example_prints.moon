print "loading module"

{
  noisy: (n) ->
    print "noisy called with", n
    n * 2

  write: (s) ->
    io.write s, "\n"
    io.stdout\write "again\n"
    s
}
