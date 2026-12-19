# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Selectors that locate elements by the text of a <label for>' do
  let(:html) do
    <<~HTML
      <label for="first">Name</label><input id="first">
      <label for="last">Name (last)</label><input id="last">
      <label>Wrapping <input id="wrapped"></label>
      <label for="go">Go</label><input type="submit" id="go">
      <label for="dup">Duplicate</label><input id="dup"><input id="dup">
      <label for="">Blank</label><input id=""><input>
      <label for="a b">Spaced</label><input id="a b"><input id="a">
      <label for="quote'id">Quoted</label><input id="quote'id">
      <label for="missing">Missing</label>
      <label for="two">Two A</label><label for="two">Two B</label><input id="two">
      <div id="scope"><label for="outside">Label inside</label><input id="inside"></div>
      <input id="outside"><label for="inside">Label outside</label>
    HTML
  end

  let(:string) { Capybara.string(html) }

  def selector_query(*args, **options)
    Capybara::Queries::SelectorQuery.new(*args, session_options: Capybara.session_options, **options)
  end

  it 'matches the same elements as joining against the labels in XPath' do
    locators = %w[Name Wrapping Go Duplicate Blank Spaced Quoted Missing Two] + ['Label inside', 'Label outside', 'e']
    scopes = [string, string.find(:css, '#scope')]

    %i[field button link_or_button].product(locators, [true, false], scopes) do |selector, locator, exact, node|
      query = selector_query(selector, locator, exact: exact)
      joined = node.find_xpath(query.xpath)
      query.resolve_for(node)

      expect(query.xpath).not_to include('/@for')
      expect(node.find_xpath(query.xpath)).to eq(joined), "#{selector} #{locator.inspect} exact: #{exact} in #{node.path}"
    end
  end

  it 'matches more labels than XPath can nest comparisons' do
    many = Capybara.string((0...1000).map { |i| %(<label for="many#{i}">Many</label><input id="many#{i}">) }.join)

    expect(many).to have_field('Many', count: 1000)
  end

  it 'renders other objects that respond to #to_xpath as before' do
    xpath = Class.new { def to_xpath(*) = './/input[@id = "first"]' }.new

    expect(string.find(:xpath, xpath)[:id]).to eq 'first'
  end

  it 'joins against the labels in XPath for drivers that wait' do
    session = Capybara::Session.new(:rack_test, ->(_env) { [200, {}, [html]] }).tap { |s| s.visit('/') }
    allow(session.driver).to receive(:wait?).and_return(true)
    query = selector_query(:field, 'Name')
    query.resolve_for(session.document)

    expect(query.xpath).to include('/@for')
  end
end
