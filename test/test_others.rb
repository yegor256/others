# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2024-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require_relative '../lib/others'
require_relative 'test__helper'

# Others main module test.
# Author:: Yegor Bugayenko (yegor256@gmail.com)
# Copyright:: Copyright (c) 2024-2026 Yegor Bugayenko
# License:: MIT
class TestOthers < Minitest::Test
  def test_as_function
    x =
      others(foo: 42) do
        @foo + 1
      end
    assert_equal(43, x.bar)
  end

  def test_as_function_with_block_attribute
    x = others(block: 42) { @block + 1 }
    assert_equal(42, x.instance_variable_get(:@block))
    assert_equal(43, x.foo)
  end

  def test_standalone_handlers_are_independent
    x = others(block: 10, handler: 2) { |_, value, call| @block + @handler + value + call.call }
    y = others(block: 5) { @block * 2 }
    assert_equal(10, y.foo)
    assert_equal(19, x.foo(3) { 4 })
    assert_equal(10, y.foo)
  end

  def test_with_named_params
    x =
      others(foo: 42) do |*args|
        @foo + args[1][:t]
      end
    assert_equal(45, x.bar(t: 3))
  end

  def test_with_regular_and_named_params
    x =
      others(foo: 42) do |*args|
        @foo + args[1] + args[2][:t]
      end
    assert_equal(47, x.bar(2, t: 3))
  end

  def test_as_function_setter
    x =
      others(map: {}) do |*args|
        k = args[0].to_s
        if k.end_with?('=')
          @map[k[..2]] = args[1]
        else
          @map[k]
        end
      end
    x.foo = 42
    assert_respond_to(x, :foo)
    assert_equal(42, x.foo)
  end

  def test_as_function_with_args
    x =
      others(foo: 42) do |*args|
        raise(ArgumentError, "Must be just two arg here, given: #{args}") unless args.size == 2
        @foo + args[1]
      end
    assert_equal(97, x.bar(55))
  end

  def test_with_block
    x =
      others(foo: 42) do |*args|
        @foo + args.last.call
      end
    assert_equal(55, x.bar { 13 })
  end

  def test_as_function_with_block
    x =
      others(foo: 42) do
        yield(42)
      end
    assert_raises(StandardError) do
      x.bar { |i| i + 1 }
    end
  end

  def test_as_class
    cx =
      Class.new do
        def foo(abc)
          abc + 1
        end
        others do |*args|
          raise(ArgumentError, "Must be just two arg here, given: #{args}") unless args.size == 2
          args[1] + 2
        end
      end
    x = cx.new
    assert_respond_to(x, :foo)
    assert_equal(43, x.foo(42))
    assert_equal(44, x.bar(42))
  end

  def test_as_class_with_block
    cx =
      Class.new do
        others do |*args|
          args[1] + args.last.call
        end
      end
    x = cx.new
    assert_equal(53, x.foo(42) { 11 })
  end

  def test_subclass_keeps_parent_block
    parent =
      Class.new do
        others { |*| :parent }
      end
    child =
      Class.new(parent) do
        others { |*| :child }
      end
    assert_equal(:parent, parent.new.speak)
    assert_equal(:child, child.new.speak)
    assert_equal(:parent, Class.new(parent).new.speak)
    assert_equal(:child, Class.new(child).new.speak)
  end

  def test_as_class_setter
    cx =
      Class.new do
        def initialize(map)
          @map = map
        end
        others do |*args|
          k = args[0].to_s
          if k.end_with?('=')
            @map[k[..2]] = args[1]
          else
            @map[k]
          end
        end
      end
    x = cx.new({})
    x.foo = 42
    assert_equal(42, x.foo)
  end
end
