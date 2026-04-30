addons = {
  [0] = 2.0,
  [1] = 3.0,
  [2] = 4.0
}

function getAddonPrice(type)
 return addons[type] or 0
end

function calcWagerPrice()
  return bet_amount * num_boards + getAddonPrice(1)
end

wager_price = calcWagerPrice()

