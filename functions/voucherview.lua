-- Run Info's voucher page on League runs: seven groups a row, scrolling past three rows, League vouchers counted.

local PER_ROW, VISIBLE_ROWS, CARD_SCALE = 7, 3, 0.8

--- How many times a League voucher has been redeemed this run.
poke_voucher_count = function(key)
  local counts = G.GAME and G.GAME.poke_voucher_counts
  if counts and counts[key] then return counts[key] end
  return (G.GAME and G.GAME.used_vouchers and G.GAME.used_vouchers[key]) and 1 or 0
end

--- Counts one redemption of a League voucher.
poke_voucher_count_add = function(key)
  G.GAME.poke_voucher_counts = G.GAME.poke_voucher_counts or {}
  G.GAME.poke_voucher_counts[key] = (G.GAME.poke_voucher_counts[key] or 0) + 1
end

local function times(value, step)
  if not value or value <= 1 then return 0 end
  return math.floor(math.log(value) / math.log(step) + 0.5)
end

--- Rebuilds counts for League vouchers redeemed before counting existed, from the state each one leaves behind.
poke_voucher_counts_backfill = function()
  if not (G.GAME and G.GAME.used_vouchers) then return end
  local counts = G.GAME.poke_voucher_counts or {}
  local hm = 0
  for _ in pairs(G.GAME.poke_hm_hands or {}) do hm = hm + 1 end
  local base_rate = POKE_LEGENDARY_BASE_RATE
  local derived = {
    v_pgc_energy = G.GAME.poke_energy_plus,
    v_pgc_pcbox = times(G.GAME.poke_negative_mult, 1.5),
    v_pgc_ribbon = G.GAME.poke_tag_copies,
    v_pgc_hmcase = hm,
    v_pgc_amulet = G.GAME.poke_money_cap_bonus and math.floor(G.GAME.poke_money_cap_bonus / 25 + 0.5),
    v_pgc_daycare = G.GAME.poke_daycare,
    v_pgc_shinycharm = times(G.GAME.poke_shiny_mult, 1.5),
    v_pgc_rarecandy = G.GAME.poke_rare_candy,
    v_pgc_gsball = G.GAME.poke_legendary_rate and base_rate and POKE_LEGENDARY_GROWTH
      and 1 + times(G.GAME.poke_legendary_rate / base_rate, POKE_LEGENDARY_GROWTH),
  }
  for key, n in pairs(derived) do
    if counts[key] == nil and G.GAME.used_vouchers[key] and type(n) == 'number' and n >= 1 then
      counts[key] = n
    end
  end
  G.GAME.poke_voucher_counts = counts
end

--- A small "xN" tag in the card's bottom-right corner.
local function count_badge(card, n, cap)
  card.children.pgc_count = UIBox({
    definition = { n = G.UIT.ROOT, config = { align = 'cm', colour = G.C.CLEAR }, nodes = {
      { n = G.UIT.R, config = { align = 'cm', padding = 0.05, r = 0.08, colour = G.C.BLACK, emboss = 0.04 }, nodes = {
        { n = G.UIT.T, config = { text = 'x' .. n .. (cap and ('/' .. cap) or ''), scale = 0.34, colour = G.C.UI.TEXT_LIGHT, shadow = true } },
      } },
    } },
    config = { align = 'bri', offset = { x = -0.06, y = -0.06 }, major = card, bond = 'Strong', parent = card },
  })
end

--- Redeemed vouchers grouped as a base and its upgrades, in pool order.
local function voucher_groups()
  local groups, group_of = {}, {}
  for _, v in ipairs(G.P_CENTER_POOLS.Voucher) do
    if G.GAME.used_vouchers[v.key] then
      local group
      for _, req in ipairs(v.requires or {}) do
        group = group or group_of[req]
      end
      if not group then
        group = {}
        groups[#groups + 1] = group
      end
      group[#group + 1] = v
      group_of[v.key] = group
    end
  end
  return groups
end

local function group_area(group, silent)
  local w = (#group == 1 and 1 or 1.33) * G.CARD_W * CARD_SCALE
  local area = CardArea(G.ROOM.T.x + 0.2 * G.ROOM.T.w / 2, G.ROOM.T.h, w, 1.07 * G.CARD_H * CARD_SCALE,
    { card_limit = math.max(2, #group), type = 'voucher', highlight_limit = 0 })
  for _, v in ipairs(group) do
    local card = Card(area.T.x + area.T.w / 2, area.T.y, G.CARD_W * CARD_SCALE, G.CARD_H * CARD_SCALE, nil,
      G.P_CENTERS[v.key], { bypass_discovery_center = true, bypass_discovery_ui = true, bypass_lock = true })
    card.ability.order = v.order
    card:start_materialize(nil, silent)
    silent = true
    area:emplace(card)
    local n = v.poke_league_voucher and poke_voucher_count(v.key) or 1
    -- Capped vouchers always show how far along they are, e.g. x1/3.
    local cap = v.poke_league_voucher and v.poke_cap
    if n > 1 or cap then count_badge(card, n, cap) end
  end
  return area, silent
end

local used_vouchers_ref = G.UIDEF.used_vouchers
function G.UIDEF.used_vouchers()
  if not (G.GAME and G.GAME.modifiers and G.GAME.modifiers.poke_league) then return used_vouchers_ref() end
  local groups = voucher_groups()
  if #groups == 0 then return used_vouchers_ref() end

  local rows, row, silent = {}, {}, false
  for i, group in ipairs(groups) do
    local area
    area, silent = group_area(group, silent)
    row[#row + 1] = { n = G.UIT.C, config = { align = 'cm', padding = 0, no_fill = true }, nodes = {
      { n = G.UIT.O, config = { object = area } },
    } }
    if #row == PER_ROW or i == #groups then
      rows[#rows + 1] = { n = G.UIT.R, config = { align = 'cm', padding = 0, no_fill = true }, nodes = row }
      row = {}
    end
  end

  local grid = { n = G.UIT.R, config = { align = 'cm' }, nodes = rows }
  local body
  if #rows > VISIBLE_ROWS and SMODS.UIScrollBox and SMODS.GUI and SMODS.GUI.scrollbar then
    local maxh = VISIBLE_ROWS * 1.07 * G.CARD_H * CARD_SCALE + 0.1
    local scrollbox = SMODS.UIScrollBox({
      content = { definition = { n = G.UIT.ROOT, config = { colour = G.C.CLEAR }, nodes = { grid } }, config = { align = 'cm' } },
      overflow = { node_config = { maxh = maxh, r = 0.1 } },
      sync_mode = 'offset',
    })
    body = {
      { n = G.UIT.C, config = { align = 'cm' }, nodes = { { n = G.UIT.O, config = { object = scrollbox } } } },
      { n = G.UIT.C, config = { align = 'cm', padding = 0.05 }, nodes = {
        SMODS.GUI.scrollbar({ w = 0.15, h = maxh - 0.1, scroll_collision_obj = scrollbox,
                              knob_h = maxh * VISIBLE_ROWS / #rows, bg_colour = { 0, 0, 0, 0.2 } }),
      } },
    }
  else
    body = { grid }
  end

  return { n = G.UIT.ROOT, config = { align = 'cm', colour = G.C.CLEAR }, nodes = {
    { n = G.UIT.R, config = { align = 'cm' }, nodes = {
      { n = G.UIT.O, config = { object = DynaText({ string = { localize('ph_vouchers_redeemed') },
        colours = { G.C.UI.TEXT_LIGHT }, bump = true, scale = 0.6 }) } },
    } },
    { n = G.UIT.R, config = { align = 'cm', minh = 0.5 }, nodes = {} },
    { n = G.UIT.R, config = { align = 'cm', colour = G.C.BLACK, r = 1, padding = 0.15, emboss = 0.05 }, nodes = body },
  } }
end
