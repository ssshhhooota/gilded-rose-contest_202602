# frozen_string_literal: true

# Manages daily quality updates for items in the Gilded Rose inn
class GildedRose
  def initialize(items)
    @items = items
  end

  def update_quality
    @items.each { |item| update_item(item) }
  end

  private

  def update_item(item)
    return if item.name == 'Sulfuras, Hand of Ragnaros'

    case item.name
    when 'Aged Brie' then update_aged_brie(item)
    when 'Backstage passes to a TAFKAL80ETC concert' then update_backstage_pass(item)
    else update_normal(item)
    end
  end

  def update_aged_brie(item)
    item.sell_in -= 1
    item.quality += item.sell_in.negative? ? 2 : 1
    item.quality = [item.quality, 50].min
  end

  def update_backstage_pass(item)
    item.sell_in -= 1
    if item.sell_in.negative?
      item.quality = 0
    else
      item.quality += backstage_increase(item.sell_in)
      item.quality = [item.quality, 50].min
    end
  end

  def backstage_increase(sell_in)
    return 3 if sell_in < 5
    return 2 if sell_in < 10

    1
  end

  def update_normal(item)
    item.sell_in -= 1
    item.quality -= item.sell_in.negative? ? 2 : 1
    item.quality = [item.quality, 0].max
  end
end

# Represents an item in the Gilded Rose inn
class Item
  attr_accessor :name, :sell_in, :quality

  def initialize(name, sell_in, quality)
    @name = name
    @sell_in = sell_in
    @quality = quality
  end

  def to_s
    "#{@name}, #{@sell_in}, #{@quality}"
  end
end
