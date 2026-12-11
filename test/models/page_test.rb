require "test_helper"

class PageTest < ActiveSupport::TestCase
  self.fixture_table_names = []

  test "only the supported page slugs are valid" do
    page = Page.new(slug: "returns", title: "Returns", body: "Return information.")

    assert_not page.valid?
    assert page.errors.added?(:slug, :inclusion, value: "returns")
  end

  test "editable pages need a title and body" do
    page = Page.new(slug: "about")

    assert_not page.valid?
    assert page.errors.added?(:title, :blank)
    assert page.errors.added?(:body, :blank)
  end
end
