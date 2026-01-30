--[[
  AnkuLua automation script
  Flow:
    1. Press SHOP (商城). If SOLD OUT image appears, press EXIT SHOP and retry.
       Continue until COIN image is seen.
    2. When COIN image is visible: press ITEM1 image -> INCREASE quantity -> BUY -> CLOSE interface.
       Repeat (INCREASE -> BUY -> CLOSE) until SOLD OUT appears, then EXIT SHOP.
    3. Press MENU -> BACKPACK. For each backpack slot (1-25) in order, if BOX image is present:
         - If ALL USE image is visible, press ALL USE; otherwise press USE.
       After all slots, CLOSE backpack and return to step 1.

  Coordinates and regions are based on 2400x2400 script dimension.
]]

immersive = false
setImmersiveMode(immersive)
genVersion = "9.0.7-pro2"
setAutoGameArea = true
pcall(autoGameArea, setAutoGameArea)
scriptDimension = 2400
Settings:setScriptDimension(true, scriptDimension)
Settings:setCompareDimension(true, scriptDimension)

local IMG = {
  COIN       = "2.png",
  BUY        = "4.png",
  CLOSE_UI   = "5.png",
  SOLD_OUT   = "6.png",
  EXIT_SHOP  = "7.png",
  SHOP       = "8.png",
  MENU       = "9.png",
  BACKPACK   = "10.png",
  BOX        = "11.png",
  ALL_USE    = "12.png",
  CLOSE_BAG  = "40.png",
  INCREASE   = "41.png",
  USE        = "42.png",
  ITEM1      = "51.png",
}

local R = {
  COIN       = Region(2226, 706, 200, 200),
  BUY        = Region(2171, 1157, 200, 200),
  CLOSE_UI   = Region(1186, 1226, 200, 200),
  SOLD_OUT   = Region(1939, 703, 200, 200),
  EXIT_SHOP  = Region(36, -25, 200, 200),
  SHOP       = Region(1751, -31, 200, 200),
  MENU       = Region(2212, -23, 200, 200),
  BACKPACK   = Region(2235, 439, 200, 200),
  BOX_LOOKUP = Region(1200, 600, 1200, 800), -- covers slots area for quick check
  ALL_USE    = Region(1500, 329, 200, 200),
  CLOSE_BAG  = Region(2239, -15, 200, 200),
  INCREASE   = Region(2189, 974, 200, 200),
  USE        = Region(1515, 233, 200, 200),
  ITEM1      = Region(2063, 584, 150, 150),
}

-- Backpack slots (center points) with a 200x200 region each
local BACKPACK_SLOTS = {
  {x = 1835, y = 636}, {x = 1971, y = 646}, {x = 1306, y = 781},
  {x = 1447, y = 780}, {x = 1582, y = 780}, {x = 1725, y = 783},
  {x = 1848, y = 781}, {x = 1985, y = 786}, {x = 1323, y = 914},
  {x = 1461, y = 906}, {x = 1587, y = 912}, {x = 1711, y = 914},
  {x = 1850, y = 914}, {x = 1979, y = 906}, {x = 1323, y = 1052},
  {x = 1446, y = 1044}, {x = 1596, y = 1037}, {x = 1718, y = 1047},
  {x = 1838, y = 1048}, {x = 1975, y = 1044}, {x = 1300, y = 1176},
  {x = 1454, y = 1162}, {x = 1578, y = 1171}, {x = 1726, y = 1173},
  {x = 1847, y = 1174},
}

local function regionAround(slot)
  return Region(slot.x - 100, slot.y - 100, 200, 200)
end

local function clickImage(region, img, label)
  if region:exists(img, 0) then
    local m = region:find(img)
    click(m)
    wait(0.1)
    return true
  end
  return false
end

local function tapRegionCenter(reg)
  local x = reg:getX() + reg:getW() / 2
  local y = reg:getY() + reg:getH() / 2
  click(Location(x, y))
  wait(0.08)
end

local function ensureShopWithCoins()
  while true do
    clickImage(R.SHOP, IMG.SHOP, "shop")
    wait(0.5)

    if clickImage(R.SOLD_OUT, IMG.SOLD_OUT, "sold_out") then
      clickImage(R.EXIT_SHOP, IMG.EXIT_SHOP, "exit_shop")
      wait(0.4)
    elseif R.COIN:exists(IMG.COIN, 0) then
      return
    else
      wait(0.4)
    end
  end
end

local function buyUntilSoldOut()
  clickImage(R.ITEM1, IMG.ITEM1, "item1")
  clickImage(R.INCREASE, IMG.INCREASE, "increase")
  clickImage(R.BUY, IMG.BUY, "buy")
  clickImage(R.CLOSE_UI, IMG.CLOSE_UI, "close_ui")

  while true do
    if R.SOLD_OUT:exists(IMG.SOLD_OUT, 0) then
      clickImage(R.EXIT_SHOP, IMG.EXIT_SHOP, "exit_shop")
      wait(0.4)
      return
    end
    clickImage(R.INCREASE, IMG.INCREASE, "increase")
    clickImage(R.BUY, IMG.BUY, "buy")
    clickImage(R.CLOSE_UI, IMG.CLOSE_UI, "close_ui")
    wait(0.3)
  end
end

local function openBackpack()
  clickImage(R.MENU, IMG.MENU, "menu")
  wait(0.3)
  clickImage(R.BACKPACK, IMG.BACKPACK, "backpack")
  wait(0.6)
end

local function useBoxes()
  for _, slot in ipairs(BACKPACK_SLOTS) do
    local reg = regionAround(slot)
    if reg:exists(IMG.BOX, 0) then
      tapRegionCenter(reg)
      wait(0.2)
      if clickImage(R.ALL_USE, IMG.ALL_USE, "all_use") then
        -- done
      elseif clickImage(R.USE, IMG.USE, "use") then
        -- done
      end
      wait(0.25)
    end
  end
  clickImage(R.CLOSE_BAG, IMG.CLOSE_BAG, "close_bag")
  wait(0.3)
end

while true do
  ensureShopWithCoins()
  buyUntilSoldOut()
  openBackpack()
  useBoxes()
end
