lib = require 'example_prints'

describe 'prints', ->
  it 'passes and prints', ->
    assert.are.equal 4, lib.noisy 2

  it 'fails and prints', ->
    assert.are.equal 5, lib.noisy 3

  it 'uses io.write', ->
    assert.are.equal 'hi', lib.write 'hi'

  it 'prints nothing', ->
    assert.is_true true

  it 'prints a lot', ->
    print string.rep 'x', 600
    assert.is_true true
