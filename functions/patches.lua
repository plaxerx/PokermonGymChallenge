-- League hooks into Pokermon helpers and the vanilla voucher pool.

-- ------------------------------------------------------- Pokermon helpers
-- Type stickers change a Joker's matchup mid-ante.
if pokermon and pokermon.apply_type_sticker then
  local inner_sticker = pokermon.apply_type_sticker
  pokermon.apply_type_sticker = function(card, sticker_type)
    inner_sticker(card, sticker_type)
    if poke_gym_refresh_joker then poke_gym_refresh_joker(card) end
  end
end

-- Boss reroll and -1 Ante vouchers are pulled from the shop on a Ball stake run: each ante's Boss is its gym.
-- Endless draws its Leaders at random, so they return past the ninth region (ante 118); -1 Ante from ante 120.
-- Each value is the last ante the voucher stays held back.
POKE_EXCLUDED_VOUCHERS = {
  v_directors_cut = POKE_LEAGUE_LAST_ANTE, v_retcon = POKE_LEAGUE_LAST_ANTE,
  v_hieroglyph = POKE_LEAGUE_LAST_ANTE + 2, v_petroglyph = POKE_LEAGUE_LAST_ANTE + 2,
}

--- Whether a League run still holds this voucher back from the shop.
poke_voucher_held_back = function(key)
  local after = POKE_EXCLUDED_VOUCHERS[key]
  local rr = G.GAME and G.GAME.round_resets
  return after ~= nil and G.GAME and G.GAME.modifiers and G.GAME.modifiers.poke_league
    and not (rr and rr.ante > after) or false
end

for key in pairs(POKE_EXCLUDED_VOUCHERS) do
  local center = G.P_CENTERS and G.P_CENTERS[key]
  if center and not center.poke_pool_gated then
    center.poke_pool_gated = true
    local inner_in_pool = center.in_pool
    center.in_pool = function(self, args)
      if poke_voucher_held_back(key) then return false end
      if type(inner_in_pool) == 'function' then return inner_in_pool(self, args) end
      return true
    end
  end
end

-- Saved Suicunes from the old Gym Challenge rework carry { percent = 10 }; they get Pokermon's own config back.
poke_restore_pokermon_jokers = function()
  for _, name in ipairs({ 'jokers', 'shop_jokers', 'pack_cards' }) do
    local area = G[name]
    for _, card in ipairs(area and area.cards or {}) do
      local extra = card.config and card.config.center_key == 'j_poke_suicune' and card.ability and card.ability.extra
      if type(extra) == 'table' and extra.chips_max == nil then
        card.ability.extra = copy_table(card.config.center.config.extra)
      end
    end
  end
end
