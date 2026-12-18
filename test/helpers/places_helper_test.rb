require "test_helper"

class PlacesHelperTest < ActionView::TestCase
  test "place_kind_tag outlines bars and homes in their own colors" do
    assert_dom_equal '<span class="tag tag-place">Bar</span>', place_kind_tag(places(:bar))
    assert_dom_equal '<span class="tag tag-place tag-home text-xs">Home</span>', place_kind_tag(places(:home), "text-xs")
  end
end
