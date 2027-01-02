# Card 9 - Print a shopping list
require_relative "../lib/shopping_list"

RSpec.describe "9 - Print a shopping list" do
  it "sums up each ingredient of the week" do
    week = [{ "flour (g)" => 200, "eggs" => 2 }, { "flour (g)" => 300, "eggs" => 3 }]

    expect(ShoppingList.new(week).to_s).to eq("eggs: 5\nflour (g): 500")
  end
end
