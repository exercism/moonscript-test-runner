Calculator = require 'concept_exercise_tasks'

describe 'concept-exercise-tasks', ->
  describe '1. Add numbers', ->
    it 'adds two positive numbers', ->
      assert.are.equal 5, Calculator.add 2, 3

    it 'adds a negative number', ->
      assert.are.equal -1, Calculator.add 2, -3

  describe '2. Subtract numbers', ->
    it 'subtracts two numbers', ->
      assert.are.equal 1, Calculator.subtract 3, 2

  describe '10. Multiply numbers', ->
    describe 'with zero', ->
      it 'returns zero', ->
        assert.are.equal 0, Calculator.multiply 3, 0

  describe 'not a task', ->
    it 'has no task id', ->
      assert.are.equal 6, Calculator.multiply 2, 3
