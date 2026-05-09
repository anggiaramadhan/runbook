require "test_helper"

class SeverityTest < ActiveSupport::TestCase
  test "from accepts integer, symbol, string, and S-label" do
    assert_equal :critical, Severity.from(1).key
    assert_equal :high, Severity.from(:high).key
    assert_equal :routine, Severity.from("routine").key
    assert_equal :critical, Severity.from("S1").key
    assert_equal :high, Severity.from("2").key
  end

  test "exposes label, word, color" do
    s = Severity.from(:critical)
    assert_equal "S1", s.label
    assert_equal "Critical", s.word
    assert_equal "#7A1F1F", s.color
  end

  test "all returns one instance per level in order" do
    keys = Severity.all.map(&:key)
    assert_equal [:critical, :high, :routine], keys
  end

  test "equality is by key" do
    assert_equal Severity.from(1), Severity.from(:critical)
    refute_equal Severity.from(1), Severity.from(:high)
  end

  test "raises for unknown values" do
    assert_raises(ArgumentError) { Severity.from(:unknown) }
    assert_raises(ArgumentError) { Severity.from("S9") }
  end
end
